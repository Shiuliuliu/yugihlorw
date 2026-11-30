/* boot.js -- brings up the web client.
 *
 * cocos2d-html5 loads this last (see project.json), calls cc.game.run(), and
 * hands control to onStart. From there:
 *
 *   1. fetch the resource manifest, the Lua sources and the data dumps
 *   2. start the wasm Lua 5.1 VM and wire the JS bridge to it
 *   3. write the game's modules into the VM's filesystem
 *   4. run lua/h5_boot.lua, which requires the game's own main.lua
 *
 * Nothing about the game's Lua is modified on the way in: the sources are the
 * same files the Android build packs.
 */
(function (global) {
	'use strict';

	var isIOS = (typeof global.__jdzcIsIOS === 'function') ? global.__jdzcIsIOS() :
		(/iPad|iPhone|iPod/.test(navigator.userAgent) || (/Mac/i.test((navigator.platform || '') + ' ' + (navigator.userAgent || '')) && navigator.maxTouchPoints > 1));
	/* The native client uses FIXED_HEIGHT with a 768px design height.  The
	 * authored scene coordinates (including FindClashArea's field at y=244)
	 * are in this logical surface; the browser viewport supplies only the
	 * scale and aspect-ratio-derived width. */
	var DESIGN_H = 768;
	var viewportW = Math.max(1, global.innerWidth || 1024);
	var viewportH = Math.max(1, global.innerHeight || 768);
	/* Replaced in onStart by what the view actually resolved to. */
	var DESIGN_W = Math.round(DESIGN_H * viewportW / viewportH);
	/* The bar's scale is the game's own. main.lua's boot chain announces its
	 * milestones as INIT_PROGRESS_40/50/60/80/100, and 100 lands immediately
	 * before it replaces the scene with RegionScene -- so the browser-side
	 * fetches fill only 0..40 and the game's numbers carry the rest. The
	 * overlay comes down on 100, which makes "bar full" and "game up" the
	 * same moment instead of leaving the player on a full bar. */
	var JS_PHASE = 0.95;
	var Boot = {
		lua: null,
		loaded: 0,
		total: 1,
		shown: 0,
		/* monotonic: a milestone never drags the bar backwards */
		progress: function (value) {
			if (!isFinite(value)) return;
			value = Math.max(0, Math.min(1, value));
			if (value <= Boot.shown) return;
			Boot.shown = value;
			var el = document.getElementById('bootProgress');
			if (el) el.value = value;
			if (global.__setBootProgress) global.__setBootProgress(value);
		},
		/* the fetch phase is only a fraction of the whole boot */
		fetchProgress: function (value) { Boot.progress(value * JS_PHASE); },
		takeOverlayDown: function () {
			if (Boot.done) return;
			Boot.done = true;
			status('running');
			var el = document.getElementById('bootOverlay');
			if (el) {
				el.style.display = 'none';
				el.style.backgroundImage = 'none';
				if (el.parentNode) {
					try { el.parentNode.removeChild(el); } catch (e) {}
				}
			}
			if (global.jdzcApi && global.jdzcApi.syncDisplayMetrics) {
				global.jdzcApi.syncDisplayMetrics();
			}
			if (!isIOS && global.jdzcPreloadCommonBattleEffects) {
				setTimeout(global.jdzcPreloadCommonBattleEffects, 2000);
			}
			if (!isIOS && global.jdzcRes && global.jdzcRes.startBackgroundPreloader) {
				global.jdzcRes.startBackgroundPreloader();
			}
		},
	};

	function fetchJson(url) {
		var bustUrl = url + (url.indexOf('?') >= 0 ? '&' : '?') + '_t=' + Date.now();
		return fetch(bustUrl, { cache: 'no-store' }).then(function (r) {
			if (!r.ok) throw new Error(r.status + ' ' + url);
			var len = Number(r.headers.get('content-length')) || 0;
			if (!r.body || !len) return r.json();
			var reader = r.body.getReader(), chunks = [], received = 0;
			function read() { return reader.read().then(function (part) {
				if (part.done) { var all = new Uint8Array(received), p = 0;
					chunks.forEach(function (c) { all.set(c, p); p += c.length; });
					return JSON.parse(new TextDecoder().decode(all)); }
				chunks.push(part.value); received += part.value.length;
			Boot.fetchProgress((Boot.loaded + received / Math.max(1, len)) / Math.max(1, Boot.total));
				return read();
			}); }
			return read();
		});
	}

	var BUNDLE_KEY = [65, 114, 99, 97, 110, 97, 83, 101, 99, 114, 101, 116, 50, 48, 50, 54]; // "ArcanaSecret2026"

	function decompressGzipBytes(u8) {
		// Priority 1: pako.ungzip (100% universal across all iOS, iPadOS, Safari, Chrome, Android, zero streaming bug)
		var pakoLib = (typeof pako !== 'undefined' && pako.ungzip) ? pako : (global.pako && global.pako.ungzip ? global.pako : null);
		if (pakoLib) {
			try {
				var decompressed = pakoLib.ungzip(u8);
				return Promise.resolve(new TextDecoder().decode(decompressed));
			} catch (pe) {
				console.warn('[boot] pako ungzip notice:', pe);
			}
		}
		// Priority 2: Native DecompressionStream with direct writer/reader
		if (typeof DecompressionStream !== 'undefined') {
			return new Promise(function (resolve, reject) {
				try {
					var ds = new DecompressionStream('gzip');
					var writer = ds.writable.getWriter();
					writer.write(u8);
					writer.close();
					var reader = ds.readable.getReader();
					var chunks = [];
					var totalLen = 0;
					function readNext() {
						reader.read().then(function (res) {
							if (res.done) {
								var out = new Uint8Array(totalLen);
								var off = 0;
								for (var i = 0; i < chunks.length; i++) {
									out.set(chunks[i], off);
									off += chunks[i].length;
								}
								resolve(new TextDecoder().decode(out));
							} else {
								chunks.push(res.value);
								totalLen += res.value.length;
								readNext();
							}
						}).catch(reject);
					}
					readNext();
				} catch (e) {
					reject(e);
				}
			});
		}
		return Promise.reject(new Error('No decompression mechanism available'));
	}

	function fetchBundle(url, fallbackUrl) {
		var bustUrl = url + (url.indexOf('?') >= 0 ? '&' : '?') + '_t=' + Date.now();
		return fetch(bustUrl, { cache: 'no-store' }).then(function (r) {
			if (!r.ok) {
				if (fallbackUrl) return fetchJson(fallbackUrl);
				throw new Error(r.status + ' ' + url);
			}
			return r.arrayBuffer().then(function (buf) {
				var u8 = new Uint8Array(buf);
				for (var i = 0; i < u8.length; i++) {
					u8[i] ^= BUNDLE_KEY[i % BUNDLE_KEY.length];
				}
				return decompressGzipBytes(u8).then(function (txt) {
					return JSON.parse(txt);
				});
			});
		}).catch(function (err) {
			console.warn('[boot] Bundle load fallback for ' + url + ':', err);
			if (fallbackUrl) return fetchJson(fallbackUrl);
			throw err;
		});
	}

	function status(text) {
		var el = document.getElementById('bootStatus');
		if (el) el.textContent = text;
		if (global.__setBootProgress) global.__setBootProgress(undefined, text);
	}

	Boot.start = function () {
		if (typeof cc !== 'undefined') {
			cc.log = function () {};
		}
		var config = global.JDZC_CONFIG;

		status('Stage 10%: Nạp Virtual FileSystem & Data Config...');
		Boot.progress(0.05);

		var ver = (global.JDZC_CONFIG && global.JDZC_CONFIG.version) || '20261029v124500';

		function safe(tag, p, timeoutMs) {
			if (!p || typeof p.then !== 'function') return Promise.resolve(p);
			var limit = timeoutMs || 45000;
			var timerId = null;
			var timer = new Promise(function (resolve) {
				timerId = setTimeout(function () {
					timerId = null;
					console.warn('[boot] ' + tag + ' timed out (' + limit + 'ms), proceeding to prevent freeze');
					resolve(null);
				}, limit);
			});
			return Promise.race([
				Promise.resolve(p).then(function (v) {
					if (timerId !== null) { clearTimeout(timerId); timerId = null; }
					return v;
				}, function (err) {
					if (timerId !== null) { clearTimeout(timerId); timerId = null; }
					throw err;
				}),
				timer
			]).catch(function (err) {
				console.warn('[boot] ' + tag + ' notice:', err);
				return null;
			});
		}

		/* Stage 1: Virtual FileSystem, Lua Sources, Data Dumps & LuaVM (0% - 15%) */
		return Promise.all([
			fetchJson('res_manifest.json?v=' + ver),
			fetchBundle('lua_bundle.bin?v=' + ver, 'lua_src.json?v=' + ver),
			fetchBundle('data_bundle.bin?v=' + ver, 'data_dumps.json?v=' + ver),
			global.LuaVM({
				print: function (text) {
					if (!text) return;
					if (text.indexOf('math.random') !== -1 || text.indexOf('updateInitiativeSkills') !== -1 || text.indexOf('skillFrozen') !== -1 || text.indexOf('[BATTLE]') !== -1 || text.indexOf('[BATTLE_STEP]') !== -1 || text.indexOf('Create DragonBones') !== -1 || text.indexOf('sendBattleUseCard') !== -1 || text.indexOf('++++++++') !== -1) return;
					console.log(text);
				}
			})
		]).then(function (all) {
			var manifest = all[0], sources = all[1], dumps = all[2], Module = all[3];
			jdzcRes.init(manifest, config.resBase);
			jdzcRes.setDumps(dumps);

			Boot.progress(0.15);
			status('Stage 25%: Nạp Ngôn Ngữ, Font Chữ & Resident UI...');

			/* Stage 2: Language, Fonts, Shaders, Resident Backgrounds & Custom UI (15% - 35%) */
			return Promise.all([
				safe('Language', jdzcRes.preloadLanguage(), 60000),
				safe('Texts', jdzcRes.preloadTexts()),
				safe('Pvr', jdzcRes.preloadPvr()),
				safe('Fonts', jdzcRes.preloadFonts()),
				safe('jindutiao', jdzcRes.loadTexture('res/particle/jindutiao.png')),
				safe('CustomAssets', jdzcRes.preloadCustomAssets ? jdzcRes.preloadCustomAssets() : Promise.resolve()),
				safe('ResidentImages', jdzcRes.preloadResidentImages ? jdzcRes.preloadResidentImages() : Promise.resolve()),
				safe('Shaders', global.jdzcPreloadShaders ? global.jdzcPreloadShaders() : Promise.resolve())
			]).then(function () {
				Boot.progress(0.35);
				status('Stage 35%: Nạp Atlas Đồ Họa Giao Diện...');

				/* Stage 3: Load All 49 UI & Card Atlases (35% - 55%) */
				var preloadList = config.preload || [];
				var index = 0;
				var concurrency = isIOS ? 4 : 10;
				function loadNextAtlas() {
					if (index >= preloadList.length) return Promise.resolve();
					var path = preloadList[index++];
					var niceName = path.replace(/^res\//, '').replace(/\.lcres$/, '');
					var p = 0.35 + (index / preloadList.length) * 0.20;
					Boot.progress(p);
					status('Stage ' + Math.round(p * 100) + '%: Nạp Atlas Giao Diện (' + index + '/' + preloadList.length + ' — ' + niceName + ')');
					return safe('Container ' + path, jdzcRes.loadContainer(path), 60000).then(loadNextAtlas);
				}
				var atlasWorkers = [];
				for (var w = 0; w < Math.min(concurrency, preloadList.length); w++) {
					atlasWorkers.push(loadNextAtlas());
				}
				return Promise.all(atlasWorkers);
			}).then(function () {
				Boot.progress(0.55);
				status('Stage 55%: Nạp Hoạt Ảnh DragonBones & Âm Thanh...');

				/* Stage 4: DragonBones Animations & Audio (55% - 70%) */
				/* Load db_bundle.bin FIRST so jdzcPreloadBattleEffects finds binCache already warm (avoids 62 duplicate fetches on cold launch) */
				return safe('DbBundle', global.jdzcLoadDbBundle ? global.jdzcLoadDbBundle() : Promise.resolve())
					.then(function () {
						return isIOS ? Promise.resolve() : safe('BattleEffects', global.jdzcPreloadBattleEffects ? global.jdzcPreloadBattleEffects() : Promise.resolve());
					})
					.then(function () {
					Boot.progress(0.60);
					if (!isIOS && jdzcRes.preloadAllAudio) {
						return jdzcRes.preloadAllAudio(function (loaded, total) {
							var p = 0.60 + (loaded / total) * 0.10;
							Boot.progress(p);
							status('Stage ' + Math.round(p * 100) + '%: Nạp Âm Thanh (' + loaded + '/' + total + ')');
						});
					}
				});
			}).then(function () {
				Boot.progress(0.70);
				status('Stage 70%: Nạp Toàn Bộ Kho Thẻ Bài...');

				/* Stage 5: Preload Card Thumbnails (70% - 95%) */
				if (isIOS) {
					return safe('IOSStarterThumb', jdzcRes.loadContainer('res/thumb_monster/10001.lcres'), 15000).then(function () {
						Boot.progress(0.95);
						status('Stage 95%: Tối ưu bộ nhớ iOS hoàn tất...');
					});
				} else if (jdzcRes.preloadAllCardThumbnails) {
					return jdzcRes.preloadAllCardThumbnails(function (loaded, total) {
						var p = 0.70 + (loaded / total) * 0.25;
						Boot.progress(p);
						status('Stage ' + Math.round(p * 100) + '%: Nạp Kho Thẻ Bài (' + loaded + ' / ' + total + ' thẻ)');
					});
				}
			}).then(function () {
				return [sources, dumps, Module];
			});
		}).then(function (all) {
			var sources = all[0], Module = all[2];

			Boot.progress(0.95);
			status('Stage 95%: Khởi Chạy Engine Lua & Module Graph...');

			var lua = new global.JdzcLua(Module);
			Boot.lua = lua;
			global.jdzcLua = lua;

			/* the game's modules, flat: basenames are unique tree-wide */
			Module.FS.mkdir('/src');
			Module.FS.mkdir('/save');
			Object.keys(sources).forEach(function (name) {
				Module.FS.writeFile('/src/' + name + '.lua', sources[name]);
			});

			lua.run(sources.bridge, 'bridge.lua');
			lua.newproxyRef = lua.getGlobalRef('__jsb_newproxy');

			lua.run('package.path = "/src/?.lua"', 'package.path');

			/* the fork registers these as native constants, and the game
			 * does arithmetic on them while modules are still loading */
			lua.setGlobal('JDZC_TRACE', !!config.trace);
			lua.setGlobal('JDZC_VERSION', config.version || '1.0.0.1089');
			lua.setGlobal('JDZC_REGION', config.region || null);
			lua.setGlobal('SCR_W', DESIGN_W);
			lua.setGlobal('SCR_H', DESIGN_H);
			var isMobileDevice = isIOS || (typeof cc !== 'undefined' && cc.sys && cc.sys.isMobile) || (/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent));
			lua.setGlobal('JDZC_IS_IOS', !!isIOS);
			lua.setGlobal('JDZC_IS_MOBILE', !!isMobileDevice);

			global.jdzcOnLuaError = function (msg) {
				console.error('[lua error] ' + msg);
			};

			cc.eventManager.addCustomListener('event_application', function (e) {
				if (Boot.done) return;
				var m = /^INIT_PROGRESS_(\d+)$/.exec(e.getUserString() || '');
				if (!m) return;
				var pct = parseInt(m[1], 10);
				var mapped = JS_PHASE + ((pct - 40) / 60) * (1 - JS_PHASE);
				Boot.progress(mapped);
				if (pct >= 100) {
					Boot.progress(1.0);
					status('Stage 100%: Hoàn tất! Chào mừng tới Yu-Gi-Oh!');
					Boot.takeOverlayDown();
				}
			});

			status('Stage 98%: Đang vào thế giới Yu-Gi-Oh!...');
			lua.run('require("h5_boot")', 'h5_boot');

			/* Safety net: a boot chain that dies before 100 would leave the
			 * player on a bar that never finishes. */
			setTimeout(Boot.takeOverlayDown, 60000);
		});
	};

	global.JdzcBoot = Boot;

	/* Fullscreen is the difference between a phone game and a web page, and
	 * the browser only grants it from a gesture -- so it rides the first tap,
	 * which the player makes anyway. The orientation is left alone on purpose:
	 * locking landscape would flip the page under a player still holding the
	 * phone upright, and #rotateHint already asks them to turn it. */

		function enterFullscreen() {
		var el = document.documentElement;
		if (document.fullscreenElement || !el.requestFullscreen) return;
		var req = el.requestFullscreen({ navigationUI: 'hide' });
		if (req && req.catch) req.catch(function () {});
	}

	cc.game.onStart = function () {
		if (global.jdzcFreeUploadedCanvases) global.jdzcFreeUploadedCanvases();
		if (global.jdzcApi && global.jdzcApi.getGraphicQuality) {
			var q = global.jdzcApi.getGraphicQuality();
			cc.view._customDpr = global.jdzcApi.resolveDpr
				? global.jdzcApi.resolveDpr(q)
				: (isIOS ? Math.min(3.0, Math.max(2.0, global.devicePixelRatio || 2.0)) : 1.5);
		} else if (isIOS) {
			cc.view._customDpr = Math.min(3.0, Math.max(2.0, global.devicePixelRatio || 2.0));
		}
		/* web/index.html already defines the authoritative viewport meta (including
		 * viewport-fit=cover for IPA/WKWebView). Disable Cocos's duplicate meta injection. */
		cc.view.adjustViewPort(false);
		cc.view.enableRetina(true);
		var frameSize = cc.view.getFrameSize ? cc.view.getFrameSize() : null;
		if (frameSize && frameSize.width > 0 && frameSize.height > 0) {
			DESIGN_W = Math.round(DESIGN_H * frameSize.width / frameSize.height);
		}
		/* Match the native Director: a fixed logical height with the width
		 * expanded to the browser aspect ratio. Fixed height in portrait too
		 * -- SHOW_ALL would frame a 1024-wide surface and leave black bars
		 * beside it for good once the player rotates into landscape. */
		cc.view.setDesignResolutionSize(DESIGN_W, DESIGN_H, cc.ResolutionPolicy.FIXED_HEIGHT);
		cc.view.resizeWithBrowserSize(true);
		/* what fixed-height actually handed us, rather than the aspect guessed
		 * from window.inner* above -- they agree, but only one is the truth */
		DESIGN_W = Math.round(cc.view.getVisibleSize().width);

		/* Prevent crash on webgl context lost */
		var canvas = document.getElementById('gameCanvas');
		if (canvas) {
			canvas.addEventListener('webglcontextlost', function (e) {
				console.warn('[WebGL] Context lost. Preventing default to allow recovery.');
				e.preventDefault();
			}, false);
		}

		/* iOS / Mobile memory watchdog: flush textures and garbage collect regularly */
		if (isIOS || (typeof cc !== 'undefined' && cc.sys && cc.sys.isMobile) || /Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent)) {
			document.addEventListener('visibilitychange', function () {
				if (document.hidden) {
					console.log('[Mobile memory] App hidden, collecting garbage and trimming textures');
					if (global.jdzcLua && global.jdzcLua.run) {
						try { global.jdzcLua.run('collectgarbage("collect"); if TextureManager and TextureManager.trim then TextureManager.trim(20) end'); } catch (e) {}
					}
					if (cc.textureCache && cc.textureCache.removeUnusedTextures) {
						try { cc.textureCache.removeUnusedTextures(); } catch (e) {}
					}
				}
			});

			setInterval(function () {
				if (global.jdzcLua && global.jdzcLua.run) {
					try { global.jdzcLua.run('collectgarbage("step", 200)'); } catch (e) {}
				}
			}, 30000);
		}

		/* Entering fullscreen and rotating both change the frame, and mobile
		 * browsers report the old one for a beat -- so re-run the resize once
		 * it has settled. cocos binds its own handler to the same events. */
		function scheduleDisplaySync() {
			setTimeout(function () {
				if (global.jdzcApi && global.jdzcApi.syncDisplayMetrics) {
					global.jdzcApi.syncDisplayMetrics();
				} else if (cc.view && cc.view._resizeEvent) {
					cc.view._resizeEvent();
				}
			}, 300);
		}
		['fullscreenchange', 'webkitfullscreenchange', 'orientationchange', 'pageshow'].forEach(function (name) {
			document.addEventListener(name, scheduleDisplaySync);
			global.addEventListener(name, scheduleDisplaySync);
		});
		if (global.visualViewport && global.visualViewport.addEventListener) {
			global.visualViewport.addEventListener('resize', scheduleDisplaySync);
		}
		document.addEventListener('touchend', function onFirstTap() {
			document.removeEventListener('touchend', onFirstTap);
			enterFullscreen();
		}, { passive: true });

		/* the game's boot chain schedules its first step on the running
		 * scene, so one has to exist before main.lua runs */
		cc.director.runScene(new cc.Scene());

		Boot.start().catch(function (e) {
			status('boot failed: ' + (e && e.stack ? e.stack : e));
			cc.error(e);
			try {
				if (!sessionStorage.getItem('yugihlor_boot_retried')) {
					sessionStorage.setItem('yugihlor_boot_retried', '1');
					var p1 = ('caches' in global) ? caches.keys().then(function (ns) { return Promise.all(ns.map(function (n) { return caches.delete(n); })); }) : Promise.resolve();
					var p2 = ('serviceWorker' in navigator) ? navigator.serviceWorker.getRegistrations().then(function (rs) { return Promise.all(rs.map(function (r) { return r.unregister(); })); }) : Promise.resolve();
					Promise.all([p1, p2]).then(function () {
						global.location.replace(global.location.pathname + '?_cb=' + Date.now());
					});
				}
			} catch (re) {}
		});
	};

	cc.game.run();
})(window);

