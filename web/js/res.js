/* res.js -- the H5 client's resource layer.
 *
 * The Android build packs the art into `.lcres` containers; the source tree
 * keeps those containers unpacked as directories, and the web client fetches
 * the loose files straight out of them. Nothing is converted offline:
 *
 *   .jpm      "JPM\1" + two lengths + a JPEG (colour) + a PNG (alpha mask).
 *             Composited into a canvas and cached as a cc.Texture2D.
 *   .png.sfb  the binary sprite-frame index for the atlas of the same name;
 *             turned into cc.SpriteFrames and put in cc.spriteFrameCache.
 *   .lan      the language table, handed back to ClientData.addLanguage.
 *   .bin      game data -- never read here, the tables come from the dumps.
 *
 * Loading is asynchronous, which the game already copes with: LoadingScene
 * drives the whole boot sequence off Data.Event.resource, loading the next
 * container each time one arrives. Every finished entry is reported back to
 * Lua through onEntry, which dispatches that event.
 */
(function (global) {
	'use strict';

	var R = {
		manifest: null,
		base: 'res/',
		onEntry: null,          /* lua: dispatches Data.Event.resource     */
		loaded: {},             /* container path -> true                  */
		inflight: {},           /* container path -> true                  */
		frameOwner: {},         /* sfb entry name -> texture key           */
		frameWaiters: {},       /* frame name -> callbacks while atlas loads */
		framesOf: {},           /* sfb entry name -> the frames it registered */
		frameContainer: {},     /* frame name -> the container that registers it */
	};

	var isIOS = (typeof global.__jdzcIsIOS === 'function') ? global.__jdzcIsIOS() :
		((typeof window !== 'undefined' && window.navigator) ?
		(/iPad|iPhone|iPod/.test(navigator.userAgent) || (/Mac/i.test((navigator.platform || '') + ' ' + (navigator.userAgent || '')) && navigator.maxTouchPoints > 1)) : false);
	var isMobileDevice = isIOS || (typeof cc !== 'undefined' && cc.sys && cc.sys.isMobile) ||
		((typeof window !== 'undefined' && window.navigator) ? /Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent || '') : false);

	var PRIORITY_CARD_IDS = [
		'30383', '30598', '30599', '30600', '30601', '30602', '30603', '30604', '30605', '30606', '30607',
		'40801', '40802', '40803', '40804', '40805', '40806', '40807', '40808', '40809', '40810',
		'40837', '21215', '40838', '40839', '30632', '12470', '12471', '12472', '12473', '40840', '40841', '12474', '40842', '40843', '12475', '40849', '21216', '12476', '40850', '40851', '40852', '40853', '40854'
	];

	function runWorkerPool(items, concurrency, handlerFn) {
		if (!items || !items.length) return Promise.resolve();
		var idx = 0;
		var nWorkers = Math.min(Math.max(1, concurrency || 4), items.length);
		function next() {
			if (idx >= items.length) return Promise.resolve();
			var item = items[idx++];
			return Promise.resolve().then(function () { return handlerFn(item); }).catch(function () {}).then(next);
		}
		var workers = [];
		for (var w = 0; w < nWorkers; w++) workers.push(next());
		return Promise.all(workers);
	}

	/* Is this container's art actually still in the sprite-frame cache?
	 *
	 * R.loaded is set once, when a container's entries land, and until now
	 * nothing ever took it back -- so anything that drops frames without
	 * going through unloadContainer left it lying. Two of those are routine:
	 * Lua's FrameCache:removeSpriteFrames() wipes the whole cache while every
	 * container that is not in the same unload list stays "loaded", and a
	 * .sfb whose fetch fails is swallowed by its own catch, so the container
	 * is marked complete with no frames at all.
	 *
	 * A container that is only re-announced hands back a container with no
	 * art: every nine-slice built from it has no sprite frame and draws
	 * nothing, which is what turns a dialog's frame box transparent with
	 * nothing inside it. Checking costs one hash lookup per frame, only on
	 * the already-loaded path.
	 */
	R.framesMissing = function (path) {
		var entries = R.entriesOf(path) || [];
		for (var i = 0; i < entries.length; i++) {
			if (!/\.sfb$/.test(entries[i])) continue;
			var names = R.framesOf[entries[i]];
			if (!names || !names.length) return true;
			for (var j = 0; j < names.length; j++) {
				/* registered-but-undrawable counts as missing too: a frame
				 * whose texture was evicted is no more use to a node than one
				 * that was never registered, and the refetch below is what puts
				 * the texture back under it (see frameDrawable). */
				if (!frameDrawable(cc.spriteFrameCache.getSpriteFrame(names[j])))
					return true;   /* one miss is enough, and keeps the log quiet */
			}
		}
		return false;
	};

	/* ------------------------------------------------------------------ *
	 * container listing
	 * ------------------------------------------------------------------ */

	R.init = function (manifest, base) {
		R.manifest = manifest;
		if (manifest && manifest.files) {
			R.filesSet = new Set(manifest.files);
		}
		if (base) R.base = base;
	};

	/* entry name -> container path, filled in by loadContainer */
	R.containerOf = {};

	R.entriesOf = function (path) {
		var direct = R.manifest.containers[path];
		if (direct) return direct;

		/* thumbnails follow one convention: <dir>/<id>.lcres/<id>.jpg or .jpm */
		var m = /^res\/([a-z_]+)\/([0-9_]+)\.lcres$/.exec(path);
		if (m) {
			var ids = R.manifest.thumbs[m[1]];
			if (ids && ids.indexOf(m[2]) >= 0) {
				var ext = (m[1] === 'thumb_rare' || m[1] === 'thumb_monster') ? '.jpm' : '.jpg';
				return [m[2] + ext];
			}
		}
		return null;
	};

	/* ------------------------------------------------------------------ *
	 * .jpm -- JPEG colour plane + PNG alpha plane
	 * ------------------------------------------------------------------ */

	function splitJpm(buf) {
		var u8 = new Uint8Array(buf);
		// Some custom assets (e.g. 12407_3.jpm) store a plain JPEG/PNG under a .jpm filename
		if (u8.length >= 3 && u8[0] === 0xFF && u8[1] === 0xD8 && u8[2] === 0xFF) {
			return [new Blob([u8], { type: 'image/jpeg' }), null];
		}
		if (u8.length >= 4 && u8[0] === 0x89 && u8[1] === 0x50 && u8[2] === 0x4E && u8[3] === 0x47) {
			return [new Blob([u8], { type: 'image/png' }), null];
		}
		var v = new DataView(buf);
		if (v.getUint8(0) !== 0x4a || v.getUint8(1) !== 0x50 ||
		    v.getUint8(2) !== 0x4d)
			throw new Error('not a .jpm');
		var jpegLen = v.getUint32(4, true), maskLen = v.getUint32(8, true);
		return [
			new Blob([new Uint8Array(buf, 12, jpegLen)], { type: 'image/jpeg' }),
			new Blob([new Uint8Array(buf, 12 + jpegLen, maskLen)], { type: 'image/png' }),
		];
	}

	function revokeImgBlob(img) {
		if (img && img._blobUrl) {
			try { URL.revokeObjectURL(img._blobUrl); } catch (e) {}
			img._blobUrl = null;
		}
	}

	function loadBlob(blob, timeoutMs) {
		return new Promise(function (resolve, reject) {
			var url = URL.createObjectURL(blob);
			var img = new Image();
			img._blobUrl = url;
			var settled = false;
			var timer = setTimeout(function () {
				if (settled) return;
				settled = true;
				revokeImgBlob(img);
				reject(new Error('loadBlob timeout'));
			}, timeoutMs || 25000);
			img.onload = function () {
				if (settled) return;
				settled = true;
				clearTimeout(timer);
				// Defer URL.revokeObjectURL until forget() after composite() draws the image
				// so iOS WebKit does not race lazy decoding against blob revocation.
				resolve(img);
			};
			img.onerror = function (e) {
				if (settled) return;
				settled = true;
				clearTimeout(timer);
				revokeImgBlob(img);
				reject(e || new Error('loadBlob error'));
			};
			img.src = url;
		});
	}

	var atlasSlots = isIOS ? 2 : 8, atlasQueue = [];
	function withAtlasSlot(task) {
		return new Promise(function (resolve, reject) {
			function run() {
				atlasSlots--;
				var done = function () {
					atlasSlots++;
					if (atlasQueue.length) atlasQueue.shift()();
				};
				Promise.resolve().then(task).then(function (v) { done(); resolve(v); },
								 function (e) { done(); reject(e); });
			}
			if (atlasSlots > 0) run(); else atlasQueue.push(run);
		});
	}

	function forget(imgs) {
		for (var i = 0; i < imgs.length; i++) {
			if (imgs[i]) {
				imgs[i].onload = imgs[i].onerror = null;
				try { imgs[i].src = ''; } catch (e) {}
				revokeImgBlob(imgs[i]);
			}
		}
	}

	/* The mask carries its coverage in luminance, not in alpha, so the two
	 * planes have to be merged per pixel. ponytail: a plain JS loop, ~15ms
	 * for a 2048x2048 atlas; move it to a GL pass if atlas loads ever show
	 * up as a hitch. */
	function composite(colour, mask) {
		var w = colour.width, h = colour.height;
		var canvas = document.createElement('canvas');
		canvas.__jdzcOwned = true;
		canvas.width = w;
		canvas.height = h;

		var ctx = canvas.getContext('2d', { willReadFrequently: true });
		ctx.drawImage(colour, 0, 0);
		var out = ctx.getImageData(0, 0, w, h);

		ctx.clearRect(0, 0, w, h);
		ctx.drawImage(mask, 0, 0, w, h);
		var alpha = ctx.getImageData(0, 0, w, h);

		var out32 = new Uint32Array(out.data.buffer);
		var alpha32 = new Uint32Array(alpha.data.buffer);
		for (var i = 0, n = out32.length; i < n; i++) {
			var alphaVal = alpha32[i] & 0xFF;
			if (alphaVal === 255) {
				out32[i] |= 0xFF000000;
				continue;
			}
			if (alphaVal === 0) {
				out32[i] = 0;
				continue;
			}
			var pix = out32[i];
			var r = (((pix & 0xFF) * alphaVal) / 255) | 0;
			var g = ((((pix >> 8) & 0xFF) * alphaVal) / 255) | 0;
			var b = ((((pix >> 16) & 0xFF) * alphaVal) / 255) | 0;
			out32[i] = r | (g << 8) | (b << 16) | (alphaVal << 24);
		}

		ctx.putImageData(out, 0, 0);
		return canvas;
	}

	/* ------------------------------------------------------------------ *
	 * .sfb -- the binary sprite frame index
	 *
	 *   uint32 count, then per frame:
	 *     uint8 name length (with the NUL), name bytes,
	 *     uint16 x, y, w, h; uint8 rotated; int16 offX, offY;
	 *     uint16 originalW, originalH
	 * ------------------------------------------------------------------ */

	function parseSfb(buf) {
		var v = new DataView(buf), u8 = new Uint8Array(buf);
		var count = v.getUint32(0, true), off = 4, frames = [];
		var dec = new TextDecoder('utf-8');

		for (var i = 0; i < count; i++) {
			var n = v.getUint8(off);
			var name = dec.decode(u8.subarray(off + 1, off + n));
			off += 1 + n;
			frames.push({
				name: name,
				x: v.getUint16(off, true),
				y: v.getUint16(off + 2, true),
				w: v.getUint16(off + 4, true),
				h: v.getUint16(off + 6, true),
				rotated: v.getUint8(off + 8) !== 0,
				ox: v.getInt16(off + 9, true),
				oy: v.getInt16(off + 11, true),
				ow: v.getUint16(off + 13, true),
				oh: v.getUint16(off + 15, true),
			});
			off += 17;
		}
		return frames;
	}

	var CUSTOM_ICON_REPLACEMENTS = {
		'card_ico_40854': { path: 'res/new/thumb/card_ico_40854.png', w: 82, h: 82 },
		'card_ico_40854_3': { path: 'res/new/thumb/card_ico_40854_3.png', w: 82, h: 82 },
		'card_ico_40853': { path: 'res/new/thumb/card_ico_40853.png', w: 82, h: 82 },
		'card_ico_40853_3': { path: 'res/new/thumb/card_ico_40853_3.png', w: 82, h: 82 },
		'card_ico_40851': { path: 'res/new/thumb/card_ico_40851.png', w: 82, h: 82 },
		'card_ico_40851_3': { path: 'res/new/thumb/card_ico_40851_3.png', w: 82, h: 82 },
		'card_ico_40852': { path: 'res/new/thumb/card_ico_40852.png', w: 82, h: 82 },
		'card_ico_40852_3': { path: 'res/new/thumb/card_ico_40852_3.png', w: 82, h: 82 },
		'card_ico_40850': { path: 'res/new/thumb/card_ico_40850.png', w: 82, h: 82 },
		'card_ico_40850_3': { path: 'res/new/thumb/card_ico_40850_3.png', w: 82, h: 82 },
		'card_ico_12476': { path: 'res/new/thumb/card_ico_12476.png', w: 82, h: 82 },
		'card_ico_12476_3': { path: 'res/new/thumb/card_ico_12476_3.png', w: 82, h: 82 },
		'card_ico_21216': { path: 'res/new/thumb/card_ico_21216.png', w: 82, h: 82 },
		'card_ico_21216_3': { path: 'res/new/thumb/card_ico_21216_3.png', w: 82, h: 82 },
		'card_ico_40849': { path: 'res/new/thumb/card_ico_40849.png', w: 82, h: 82 },
		'card_ico_40849_3': { path: 'res/new/thumb/card_ico_40849_3.png', w: 82, h: 82 },
		'card_ico_40848': { path: 'res/new/thumb/card_ico_40848.png', w: 82, h: 82 },
		'card_ico_40848_3': { path: 'res/new/thumb/card_ico_40848_3.png', w: 82, h: 82 },
		'card_ico_40847': { path: 'res/new/thumb/card_ico_40847.png', w: 82, h: 82 },
		'card_ico_40847_3': { path: 'res/new/thumb/card_ico_40847_3.png', w: 82, h: 82 },
		'card_ico_40846': { path: 'res/new/thumb/card_ico_40846.png', w: 82, h: 82 },
		'card_ico_40846_3': { path: 'res/new/thumb/card_ico_40846_3.png', w: 82, h: 82 },
		'card_ico_30632_3': { path: 'res/new/thumb/card_ico_30632_3.png', w: 82, h: 82 },
		'card_ico_30632': { path: 'res/new/thumb/card_ico_30632.png', w: 82, h: 82 },
		'card_ico_12452_3': { path: 'res/new/thumb/card_ico_12452_3.png', w: 82, h: 82 },
		'card_ico_12452': { path: 'res/new/thumb/card_ico_12452.png', w: 82, h: 82 },
		'card_ico_12453_3': { path: 'res/new/thumb/card_ico_12453_3.png', w: 82, h: 82 },
		'card_ico_12453': { path: 'res/new/thumb/card_ico_12453.png', w: 82, h: 82 },
		'card_ico_12454_3': { path: 'res/new/thumb/card_ico_12454_3.png', w: 82, h: 82 },
		'card_ico_12454': { path: 'res/new/thumb/card_ico_12454.png', w: 82, h: 82 },
		'card_ico_12455_3': { path: 'res/new/thumb/card_ico_12455_3.png', w: 82, h: 82 },
		'card_ico_12455': { path: 'res/new/thumb/card_ico_12455.png', w: 82, h: 82 },
		'card_ico_12456_3': { path: 'res/new/thumb/card_ico_12456_3.png', w: 82, h: 82 },
		'card_ico_12456': { path: 'res/new/thumb/card_ico_12456.png', w: 82, h: 82 },
		'card_ico_12457_3': { path: 'res/new/thumb/card_ico_12457_3.png', w: 82, h: 82 },
		'card_ico_12457': { path: 'res/new/thumb/card_ico_12457.png', w: 82, h: 82 },
		'card_ico_40825_3': { path: 'res/new/thumb/card_ico_40825_3.png', w: 82, h: 82 },
		'card_ico_40825': { path: 'res/new/thumb/card_ico_40825.png', w: 82, h: 82 },
		'card_ico_40826_3': { path: 'res/new/thumb/card_ico_40826_3.png', w: 82, h: 82 },
		'card_ico_40826': { path: 'res/new/thumb/card_ico_40826.png', w: 82, h: 82 },
		'card_ico_40827_3': { path: 'res/new/thumb/card_ico_40827_3.png', w: 82, h: 82 },
		'card_ico_40827': { path: 'res/new/thumb/card_ico_40827.png', w: 82, h: 82 },
		'card_ico_40828_3': { path: 'res/new/thumb/card_ico_40828_3.png', w: 82, h: 82 },
		'card_ico_40828': { path: 'res/new/thumb/card_ico_40828.png', w: 82, h: 82 },
		'card_ico_40829_3': { path: 'res/new/thumb/card_ico_40829_3.png', w: 82, h: 82 },
		'card_ico_40829': { path: 'res/new/thumb/card_ico_40829.png', w: 82, h: 82 },
		'card_ico_40830_3': { path: 'res/new/thumb/card_ico_40830_3.png', w: 82, h: 82 },
		'card_ico_40830': { path: 'res/new/thumb/card_ico_40830.png', w: 82, h: 82 },
		'card_ico_21205_3': { path: 'res/new/thumb/card_ico_21205_3.png', w: 82, h: 82 },
		'card_ico_21205': { path: 'res/new/thumb/card_ico_21205.png', w: 82, h: 82 },
		'card_ico_21206_3': { path: 'res/new/thumb/card_ico_21206_3.png', w: 82, h: 82 },
		'card_ico_21206': { path: 'res/new/thumb/card_ico_21206.png', w: 82, h: 82 },
		'card_ico_21207_3': { path: 'res/new/thumb/card_ico_21207_3.png', w: 82, h: 82 },
		'card_ico_21207': { path: 'res/new/thumb/card_ico_21207.png', w: 82, h: 82 },
		'card_ico_21208_3': { path: 'res/new/thumb/card_ico_21208_3.png', w: 82, h: 82 },
		'card_ico_21208': { path: 'res/new/thumb/card_ico_21208.png', w: 82, h: 82 },
		'card_ico_21209_3': { path: 'res/new/thumb/card_ico_21209_3.png', w: 82, h: 82 },
		'card_ico_21209': { path: 'res/new/thumb/card_ico_21209.png', w: 82, h: 82 },
		'card_ico_21210_3': { path: 'res/new/thumb/card_ico_21210_3.png', w: 82, h: 82 },
		'card_ico_21210': { path: 'res/new/thumb/card_ico_21210.png', w: 82, h: 82 },
		'card_ico_21211_3': { path: 'res/new/thumb/card_ico_21211_3.png', w: 82, h: 82 },
		'card_ico_21211': { path: 'res/new/thumb/card_ico_21211.png', w: 82, h: 82 },
		'card_ico_12458_3': { path: 'res/new/thumb/card_ico_12458_3.png', w: 82, h: 82 },
		'card_ico_12458': { path: 'res/new/thumb/card_ico_12458.png', w: 82, h: 82 },
		'card_ico_40831_3': { path: 'res/new/thumb/card_ico_40831_3.png', w: 82, h: 82 },
		'card_ico_40831': { path: 'res/new/thumb/card_ico_40831.png', w: 82, h: 82 },
		'card_ico_40832_3': { path: 'res/new/thumb/card_ico_40832_3.png', w: 82, h: 82 },
		'card_ico_40832': { path: 'res/new/thumb/card_ico_40832.png', w: 82, h: 82 },
		'card_ico_40833_3': { path: 'res/new/thumb/card_ico_40833_3.png', w: 82, h: 82 },
		'card_ico_40833': { path: 'res/new/thumb/card_ico_40833.png', w: 82, h: 82 },
		'card_ico_12460_3': { path: 'res/new/thumb/card_ico_12460_3.png', w: 82, h: 82 },
		'card_ico_12460': { path: 'res/new/thumb/card_ico_12460.png', w: 82, h: 82 },
		'card_ico_12461_3': { path: 'res/new/thumb/card_ico_12461_3.png', w: 82, h: 82 },
		'card_ico_12461': { path: 'res/new/thumb/card_ico_12461.png', w: 82, h: 82 },
		'card_ico_21214_3': { path: 'res/new/thumb/card_ico_21214_3.png', w: 82, h: 82 },
		'card_ico_21214': { path: 'res/new/thumb/card_ico_21214.png', w: 82, h: 82 },
		'card_ico_30624_3': { path: 'res/new/thumb/card_ico_30624_3.png', w: 82, h: 82 },
		'card_ico_30624': { path: 'res/new/thumb/card_ico_30624.png', w: 82, h: 82 },
		'card_ico_12462_3': { path: 'res/new/thumb/card_ico_12462_3.png', w: 82, h: 82 },
		'card_ico_12462': { path: 'res/new/thumb/card_ico_12462.png', w: 82, h: 82 },
		'card_ico_30625_3': { path: 'res/new/thumb/card_ico_30625_3.png', w: 82, h: 82 },
		'card_ico_30625': { path: 'res/new/thumb/card_ico_30625.png', w: 82, h: 82 },
		'card_ico_12463_3': { path: 'res/new/thumb/card_ico_12463_3.png', w: 82, h: 82 },
		'card_ico_12463': { path: 'res/new/thumb/card_ico_12463.png', w: 82, h: 82 },
		'card_ico_30626_3': { path: 'res/new/thumb/card_ico_30626_3.png', w: 82, h: 82 },
		'card_ico_30626': { path: 'res/new/thumb/card_ico_30626.png', w: 82, h: 82 },
		'card_ico_12464_3': { path: 'res/new/thumb/card_ico_12464_3.png', w: 82, h: 82 },
		'card_ico_12464': { path: 'res/new/thumb/card_ico_12464.png', w: 82, h: 82 },
		'card_ico_30627_3': { path: 'res/new/thumb/card_ico_30627_3.png', w: 82, h: 82 },
		'card_ico_30627': { path: 'res/new/thumb/card_ico_30627.png', w: 82, h: 82 },
		'card_ico_12465_3': { path: 'res/new/thumb/card_ico_12465_3.png', w: 82, h: 82 },
		'card_ico_12465': { path: 'res/new/thumb/card_ico_12465.png', w: 82, h: 82 },
		'card_ico_30628_3': { path: 'res/new/thumb/card_ico_30628_3.png', w: 82, h: 82 },
		'card_ico_30628': { path: 'res/new/thumb/card_ico_30628.png', w: 82, h: 82 },
		'card_ico_12466_3': { path: 'res/new/thumb/card_ico_12466_3.png', w: 82, h: 82 },
		'card_ico_12466': { path: 'res/new/thumb/card_ico_12466.png', w: 82, h: 82 },
		'card_ico_30629_3': { path: 'res/new/thumb/card_ico_30629_3.png', w: 82, h: 82 },
		'card_ico_30629': { path: 'res/new/thumb/card_ico_30629.png', w: 82, h: 82 },
		'card_ico_12467_3': { path: 'res/new/thumb/card_ico_12467_3.png', w: 82, h: 82 },
		'card_ico_12467': { path: 'res/new/thumb/card_ico_12467.png', w: 82, h: 82 },
		'card_ico_40834_3': { path: 'res/new/thumb/card_ico_40834_3.png', w: 82, h: 82 },
		'card_ico_40834': { path: 'res/new/thumb/card_ico_40834.png', w: 82, h: 82 },
		'card_ico_40835_3': { path: 'res/new/thumb/card_ico_40835_3.png', w: 82, h: 82 },
		'card_ico_40835': { path: 'res/new/thumb/card_ico_40835.png', w: 82, h: 82 },
		'card_ico_40836_3': { path: 'res/new/thumb/card_ico_40836_3.png', w: 82, h: 82 },
		'card_ico_40836': { path: 'res/new/thumb/card_ico_40836.png', w: 82, h: 82 },
		'card_ico_30630_3': { path: 'res/new/thumb/card_ico_30630_3.png', w: 82, h: 82 },
		'card_ico_30630': { path: 'res/new/thumb/card_ico_30630.png', w: 82, h: 82 },
		'card_ico_12468_3': { path: 'res/new/thumb/card_ico_12468_3.png', w: 82, h: 82 },
		'card_ico_12468': { path: 'res/new/thumb/card_ico_12468.png', w: 82, h: 82 },
		'card_ico_30631_3': { path: 'res/new/thumb/card_ico_30631_3.png', w: 82, h: 82 },
		'card_ico_30631': { path: 'res/new/thumb/card_ico_30631.png', w: 82, h: 82 },
		'card_ico_12469_3': { path: 'res/new/thumb/card_ico_12469_3.png', w: 82, h: 82 },
		'card_ico_12469': { path: 'res/new/thumb/card_ico_12469.png', w: 82, h: 82 },
		'card_ico_40837_3': { path: 'res/new/thumb/card_ico_40837_3.png', w: 82, h: 82 },
		'card_ico_40837': { path: 'res/new/thumb/card_ico_40837.png', w: 82, h: 82 },
		'card_ico_21215_3': { path: 'res/new/thumb/card_ico_21215_3.png', w: 82, h: 82 },
		'card_ico_21215': { path: 'res/new/thumb/card_ico_21215.png', w: 82, h: 82 },
		'card_ico_40838_3': { path: 'res/new/thumb/card_ico_40838_3.png', w: 82, h: 82 },
		'card_ico_40838': { path: 'res/new/thumb/card_ico_40838.png', w: 82, h: 82 },
		'card_ico_40839_3': { path: 'res/new/thumb/card_ico_40839_3.png', w: 82, h: 82 },
		'card_ico_40843_3': { path: 'res/new/thumb/card_ico_40843_3.png', w: 82, h: 82 },
		'card_ico_40843': { path: 'res/new/thumb/card_ico_40843.png', w: 82, h: 82 },
		'card_ico_12475_3': { path: 'res/new/thumb/card_ico_12475_3.png', w: 82, h: 82 },
		'card_ico_12475': { path: 'res/new/thumb/card_ico_12475.png', w: 82, h: 82 },
		'card_ico_40842_3': { path: 'res/new/thumb/card_ico_40842_3.png', w: 82, h: 82 },
		'card_ico_40842': { path: 'res/new/thumb/card_ico_40842.png', w: 82, h: 82 },
		'card_ico_12474_3': { path: 'res/new/thumb/card_ico_12474_3.png', w: 82, h: 82 },
		'card_ico_12474': { path: 'res/new/thumb/card_ico_12474.png', w: 82, h: 82 },
		'card_ico_40839': { path: 'res/new/thumb/card_ico_40839.png', w: 82, h: 82 },
		'card_ico_12473_3': { path: 'res/new/thumb/card_ico_12473_3.png', w: 82, h: 82 },
		'card_ico_12473': { path: 'res/new/thumb/card_ico_12473.png', w: 82, h: 82 },
		'card_ico_40840_3': { path: 'res/new/thumb/card_ico_40840_3.png', w: 82, h: 82 },
		'card_ico_40840': { path: 'res/new/thumb/card_ico_40840.png', w: 82, h: 82 },
		'card_ico_40841_3': { path: 'res/new/thumb/card_ico_40841_3.png', w: 82, h: 82 },
		'card_ico_40841': { path: 'res/new/thumb/card_ico_40841.png', w: 82, h: 82 },
		'card_ico_12472_3': { path: 'res/new/thumb/card_ico_12472_3.png', w: 82, h: 82 },
		'card_ico_12472': { path: 'res/new/thumb/card_ico_12472.png', w: 82, h: 82 },
		'card_ico_12471_3': { path: 'res/new/thumb/card_ico_12471_3.png', w: 82, h: 82 },
		'card_ico_12471': { path: 'res/new/thumb/card_ico_12471.png', w: 82, h: 82 },
		'card_ico_12470_3': { path: 'res/new/thumb/card_ico_12470_3.png', w: 82, h: 82 },
		'card_ico_12470': { path: 'res/new/thumb/card_ico_12470.png', w: 82, h: 82 },
		'card_ico_12459_3': { path: 'res/new/thumb/card_ico_12459_3.png', w: 82, h: 82 },
		'card_ico_12459': { path: 'res/new/thumb/card_ico_12459.png', w: 82, h: 82 },
		'card_ico_21212_3': { path: 'res/new/thumb/card_ico_21212_3.png', w: 82, h: 82 },
		'card_ico_21212': { path: 'res/new/thumb/card_ico_21212.png', w: 82, h: 82 },
		'card_ico_21213_3': { path: 'res/new/thumb/card_ico_21213_3.png', w: 82, h: 82 },
		'card_ico_21213': { path: 'res/new/thumb/card_ico_21213.png', w: 82, h: 82 },
		'card_ico_30620_3': { path: 'res/new/thumb/card_ico_30620_3.png', w: 82, h: 82 },
		'card_ico_30620': { path: 'res/new/thumb/card_ico_30620.png', w: 82, h: 82 },
		'card_ico_30621_3': { path: 'res/new/thumb/card_ico_30621_3.png', w: 82, h: 82 },
		'card_ico_30621': { path: 'res/new/thumb/card_ico_30621.png', w: 82, h: 82 },
		'card_ico_30622_3': { path: 'res/new/thumb/card_ico_30622_3.png', w: 82, h: 82 },
		'card_ico_30622': { path: 'res/new/thumb/card_ico_30622.png', w: 82, h: 82 },
		'card_ico_30623_3': { path: 'res/new/thumb/card_ico_30623_3.png', w: 82, h: 82 },
		'card_ico_30623': { path: 'res/new/thumb/card_ico_30623.png', w: 82, h: 82 },
		'card_ico_12451_3': { path: 'res/new/thumb/card_ico_12451_3.png', w: 82, h: 82 },
		'card_ico_12451': { path: 'res/new/thumb/card_ico_12451.png', w: 82, h: 82 },
		'card_ico_12450_3': { path: 'res/new/thumb/card_ico_12450_3.png', w: 82, h: 82 },
		'card_ico_12450': { path: 'res/new/thumb/card_ico_12450.png', w: 82, h: 82 },
		'card_ico_30619_3': { path: 'res/new/thumb/card_ico_30619_3.png', w: 82, h: 82 },
		'card_ico_30619': { path: 'res/new/thumb/card_ico_30619.png', w: 82, h: 82 },
		'card_ico_12446_3': { path: 'res/new/thumb/card_ico_12446_3.png', w: 82, h: 82 },
		'card_ico_12446': { path: 'res/new/thumb/card_ico_12446.png', w: 82, h: 82 },
		'card_ico_12445_3': { path: 'res/new/thumb/card_ico_12445_3.png', w: 82, h: 82 },
		'card_ico_12445': { path: 'res/new/thumb/card_ico_12445.png', w: 82, h: 82 },
		'card_ico_12444_3': { path: 'res/new/thumb/card_ico_12444_3.png', w: 82, h: 82 },
		'card_ico_12444': { path: 'res/new/thumb/card_ico_12444.png', w: 82, h: 82 },
		'card_ico_12443_3': { path: 'res/new/thumb/card_ico_12443_3.png', w: 82, h: 82 },
		'card_ico_12443': { path: 'res/new/thumb/card_ico_12443.png', w: 82, h: 82 },
		'card_ico_10086': { path: 'res/new/thumb/card_ico_10086.png', w: 82, h: 82 },
		'card_ico_10086_3': { path: 'res/new/thumb/card_ico_10086_3.png', w: 82, h: 82 },
		'card_ico_12442': { path: 'res/new/thumb/card_ico_12442.png', w: 82, h: 82 },
		'card_ico_12442_3': { path: 'res/new/thumb/card_ico_12442_3.png', w: 82, h: 82 },
		'card_ico_40817': { path: 'res/new/thumb/card_ico_40817.png', w: 82, h: 82 },
		'card_ico_40817_3': { path: 'res/new/thumb/card_ico_40817_3.png', w: 82, h: 82 },
		'card_ico_40818': { path: 'res/new/thumb/card_ico_40818.png', w: 82, h: 82 },
		'card_ico_40818_3': { path: 'res/new/thumb/card_ico_40818_3.png', w: 82, h: 82 },
		'card_ico_30618': { path: 'res/new/thumb/card_ico_30618.png', w: 82, h: 82 },
		'card_ico_30618_3': { path: 'res/new/thumb/card_ico_30618_3.png', w: 82, h: 82 },
		'card_ico_21203': { path: 'res/new/thumb/card_ico_21203.png', w: 82, h: 82 },
		'card_ico_21203_3': { path: 'res/new/thumb/card_ico_21203_3.png', w: 82, h: 82 },
		'card_ico_40816': { path: 'res/new/thumb/card_ico_40816.png', w: 82, h: 82 },
		'card_ico_40816_3': { path: 'res/new/thumb/card_ico_40816_3.png', w: 82, h: 82 },
		'card_ico_12420': { path: 'res/new/thumb/card_ico_12420.png', w: 82, h: 82 },
		'card_ico_12420_3': { path: 'res/new/thumb/card_ico_12420_3.png', w: 82, h: 82 },
		'card_ico_40798': { path: 'res/new/thumb/card_ico_40798.png', w: 82, h: 82 },
		'card_ico_40798_3': { path: 'res/new/thumb/card_ico_40798_3.png', w: 82, h: 82 },
		'card_ico_12421': { path: 'res/new/thumb/card_ico_12421.png', w: 82, h: 82 },
		'card_ico_12421_3': { path: 'res/new/thumb/card_ico_12421_3.png', w: 82, h: 82 },
		'card_ico_12422': { path: 'res/new/thumb/card_ico_12422.png', w: 82, h: 82 },
		'card_ico_12422_3': { path: 'res/new/thumb/card_ico_12422_3.png', w: 82, h: 82 },
		'card_ico_40799': { path: 'res/new/thumb/card_ico_40799.png', w: 82, h: 82 },
		'card_ico_40799_3': { path: 'res/new/thumb/card_ico_40799_3.png', w: 82, h: 82 },
		'card_ico_40800': { path: 'res/new/thumb/card_ico_40800.png', w: 82, h: 82 },
		'card_ico_40800_3': { path: 'res/new/thumb/card_ico_40800_3.png', w: 82, h: 82 },
		'card_ico_40801': { path: 'res/new/thumb/card_ico_40801.png', w: 82, h: 82 },
		'card_ico_40801_3': { path: 'res/new/thumb/card_ico_40801_3.png', w: 82, h: 82 },
		'card_ico_12423': { path: 'res/new/thumb/card_ico_12423.png', w: 82, h: 82 },
		'card_ico_12423_3': { path: 'res/new/thumb/card_ico_12423_3.png', w: 82, h: 82 },
		'card_ico_12424': { path: 'res/new/thumb/card_ico_12424.png', w: 82, h: 82 },
		'card_ico_12424_3': { path: 'res/new/thumb/card_ico_12424_3.png', w: 82, h: 82 },
		'card_ico_40802': { path: 'res/new/thumb/card_ico_40802.png', w: 82, h: 82 },
		'card_ico_40802_3': { path: 'res/new/thumb/card_ico_40802_3.png', w: 82, h: 82 },
		'card_ico_40803': { path: 'res/new/thumb/card_ico_40803.png', w: 82, h: 82 },
		'card_ico_40803_3': { path: 'res/new/thumb/card_ico_40803_3.png', w: 82, h: 82 },
		'card_ico_40804': { path: 'res/new/thumb/card_ico_40804.png', w: 82, h: 82 },
		'card_ico_40804_3': { path: 'res/new/thumb/card_ico_40804_3.png', w: 82, h: 82 },
		'card_ico_12425': { path: 'res/new/thumb/card_ico_12425.png', w: 82, h: 82 },
		'card_ico_12425_3': { path: 'res/new/thumb/card_ico_12425_3.png', w: 82, h: 82 },
		'card_ico_21188': { path: 'res/new/thumb/card_ico_21188.png', w: 82, h: 82 },
		'card_ico_21188_3': { path: 'res/new/thumb/card_ico_21188_3.png', w: 82, h: 82 },
		'card_ico_30610': { path: 'res/new/thumb/card_ico_30610.png', w: 82, h: 82 },
		'card_ico_30610_3': { path: 'res/new/thumb/card_ico_30610_3.png', w: 82, h: 82 },
		'card_ico_12426': { path: 'res/new/thumb/card_ico_12426.png', w: 82, h: 82 },
		'card_ico_12426_3': { path: 'res/new/thumb/card_ico_12426_3.png', w: 82, h: 82 },
		'card_ico_12427': { path: 'res/new/thumb/card_ico_12427.png', w: 82, h: 82 },
		'card_ico_12427_3': { path: 'res/new/thumb/card_ico_12427_3.png', w: 82, h: 82 },
		'card_ico_21189': { path: 'res/new/thumb/card_ico_21189.png', w: 82, h: 82 },
		'card_ico_21189_3': { path: 'res/new/thumb/card_ico_21189_3.png', w: 82, h: 82 },
		'card_ico_21190': { path: 'res/new/thumb/card_ico_21190.png', w: 82, h: 82 },
		'card_ico_21190_3': { path: 'res/new/thumb/card_ico_21190_3.png', w: 82, h: 82 },
		'card_ico_30611': { path: 'res/new/thumb/card_ico_30611.png', w: 82, h: 82 },
		'card_ico_30611_3': { path: 'res/new/thumb/card_ico_30611_3.png', w: 82, h: 82 },
		'card_ico_12428': { path: 'res/new/thumb/card_ico_12428.png', w: 82, h: 82 },
		'card_ico_12428_3': { path: 'res/new/thumb/card_ico_12428_3.png', w: 82, h: 82 },
		'card_ico_21191': { path: 'res/new/thumb/card_ico_21191.png', w: 82, h: 82 },
		'card_ico_21191_3': { path: 'res/new/thumb/card_ico_21191_3.png', w: 82, h: 82 },
		'card_ico_12429': { path: 'res/new/thumb/card_ico_12429.png', w: 82, h: 82 },
		'card_ico_12429_3': { path: 'res/new/thumb/card_ico_12429_3.png', w: 82, h: 82 },
		'card_ico_12419': { path: 'res/new/thumb/card_ico_12419.png', w: 82, h: 82 },
		'card_ico_12419_3': { path: 'res/new/thumb/card_ico_12419_3.png', w: 82, h: 82 },
		'card_ico_40797': { path: 'res/new/thumb/card_ico_40797.png', w: 82, h: 82 },
		'card_ico_40797_3': { path: 'res/new/thumb/card_ico_40797_3.png', w: 82, h: 82 },
		'card_ico_12418': { path: 'res/new/thumb/card_ico_12418.png', w: 82, h: 82 },
		'card_ico_12418_3': { path: 'res/new/thumb/card_ico_12418_3.png', w: 82, h: 82 },
		'card_ico_12417': { path: 'res/new/thumb/card_ico_12417.png', w: 82, h: 82 },
		'card_ico_12417_3': { path: 'res/new/thumb/card_ico_12417_3.png', w: 82, h: 82 },
		'card_ico_21185': { path: 'res/new/thumb/card_ico_21185.png', w: 82, h: 82 },
		'card_ico_21185_3': { path: 'res/new/thumb/card_ico_21185_3.png', w: 82, h: 82 },
		'card_ico_21186': { path: 'res/new/thumb/card_ico_21186.png', w: 82, h: 82 },
		'card_ico_21186_3': { path: 'res/new/thumb/card_ico_21186_3.png', w: 82, h: 82 },
		'card_ico_21187': { path: 'res/new/thumb/card_ico_21187.png', w: 82, h: 82 },
		'card_ico_21187_3': { path: 'res/new/thumb/card_ico_21187_3.png', w: 82, h: 82 },
		'card_ico_12416': { path: 'res/new/thumb/card_ico_12416.png', w: 82, h: 82 },
		'card_ico_12416_3': { path: 'res/new/thumb/card_ico_12416_3.png', w: 82, h: 82 },
		'card_ico_12415': { path: 'res/new/thumb/card_ico_12415.png', w: 82, h: 82 },
		'card_ico_12415_3': { path: 'res/new/thumb/card_ico_12415_3.png', w: 82, h: 82 },
		'card_ico_40794': { path: 'res/new/thumb/card_ico_40794.png', w: 82, h: 82 },
		'card_ico_40794_3': { path: 'res/new/thumb/card_ico_40794_3.png', w: 82, h: 82 },
		'card_ico_40795': { path: 'res/new/thumb/card_ico_40795.png', w: 82, h: 82 },
		'card_ico_40795_3': { path: 'res/new/thumb/card_ico_40795_3.png', w: 82, h: 82 },
		'card_ico_21184': { path: 'res/new/thumb/card_ico_21184.png', w: 82, h: 82 },
		'card_ico_21184_3': { path: 'res/new/thumb/card_ico_21184_3.png', w: 82, h: 82 },
		'card_ico_40796': { path: 'res/new/thumb/card_ico_40796.png', w: 82, h: 82 },
		'card_ico_40796_3': { path: 'res/new/thumb/card_ico_40796_3.png', w: 82, h: 82 },
		'card_ico_12413': { path: 'res/new/thumb/card_ico_12413.png', w: 82, h: 82 },
		'card_ico_12413_3': { path: 'res/new/thumb/card_ico_12413_3.png', w: 82, h: 82 },
		'card_ico_12414': { path: 'res/new/thumb/card_ico_12414.png', w: 82, h: 82 },
		'card_ico_12414_3': { path: 'res/new/thumb/card_ico_12414_3.png', w: 82, h: 82 },
		'card_ico_30609': { path: 'res/new/thumb/card_ico_30609.png', w: 82, h: 82 },
		'card_ico_30609_3': { path: 'res/new/thumb/card_ico_30609_3.png', w: 82, h: 82 },
		'card_ico_40789': { path: 'res/new/thumb/card_ico_40789.png', w: 82, h: 82 },
		'card_ico_40789_3': { path: 'res/new/thumb/card_ico_40789_3.png', w: 82, h: 82 },
		'card_ico_12411': { path: 'res/new/thumb/card_ico_12411.png', w: 82, h: 82 },
		'card_ico_12411_3': { path: 'res/new/thumb/card_ico_12411_3.png', w: 82, h: 82 },
		'card_ico_40790': { path: 'res/new/thumb/card_ico_40790.png', w: 82, h: 82 },
		'card_ico_40790_3': { path: 'res/new/thumb/card_ico_40790_3.png', w: 82, h: 82 },
		'card_ico_40791': { path: 'res/new/thumb/card_ico_40791.png', w: 82, h: 82 },
		'card_ico_40791_3': { path: 'res/new/thumb/card_ico_40791_3.png', w: 82, h: 82 },
		'card_ico_40792': { path: 'res/new/thumb/card_ico_40792.png', w: 82, h: 82 },
		'card_ico_40792_3': { path: 'res/new/thumb/card_ico_40792_3.png', w: 82, h: 82 },
		'card_ico_40793': { path: 'res/new/thumb/card_ico_40793.png', w: 82, h: 82 },
		'card_ico_40793_3': { path: 'res/new/thumb/card_ico_40793_3.png', w: 82, h: 82 },
		'card_ico_12412': { path: 'res/new/thumb/card_ico_12412.png', w: 82, h: 82 },
		'card_ico_12412_3': { path: 'res/new/thumb/card_ico_12412_3.png', w: 82, h: 82 },
		'card_ico_21183': { path: 'res/new/thumb/card_ico_21183.png', w: 82, h: 82 },
		'card_ico_21183_3': { path: 'res/new/thumb/card_ico_21183_3.png', w: 82, h: 82 },
		'card_ico_12409': { path: 'res/new/thumb/card_ico_12409.png', w: 82, h: 82 },
		'card_ico_12409_3': { path: 'res/new/thumb/card_ico_12409_3.png', w: 82, h: 82 },
		'card_ico_12410': { path: 'res/new/thumb/card_ico_12410.png', w: 82, h: 82 },
		'card_ico_12410_3': { path: 'res/new/thumb/card_ico_12410_3.png', w: 82, h: 82 },
		'card_ico_40787': { path: 'res/new/thumb/card_ico_40787.png', w: 82, h: 82 },
		'card_ico_40787_3': { path: 'res/new/thumb/card_ico_40787_3.png', w: 82, h: 82 },
		'card_ico_40788': { path: 'res/new/thumb/card_ico_40788.png', w: 82, h: 82 },
		'card_ico_40788_3': { path: 'res/new/thumb/card_ico_40788_3.png', w: 82, h: 82 },
		'card_ico_40785': { path: 'res/new/thumb/card_ico_40785.png', w: 82, h: 82 },
		'card_ico_40785_3': { path: 'res/new/thumb/card_ico_40785_3.png', w: 82, h: 82 },
		'card_ico_40786': { path: 'res/new/thumb/card_ico_40786.png', w: 82, h: 82 },
		'card_ico_40786_3': { path: 'res/new/thumb/card_ico_40786_3.png', w: 82, h: 82 },
		'card_ico_12408': { path: 'res/new/thumb/card_ico_12408.png', w: 82, h: 82 },
		'card_ico_12408_3': { path: 'res/new/thumb/card_ico_12408_3.png', w: 82, h: 82 },
		'card_ico_12407': { path: 'res/new/thumb/card_ico_12407.png', w: 82, h: 82 },
		'card_ico_12407_3': { path: 'res/new/thumb/card_ico_12407_3.png', w: 82, h: 82 },
		'card_ico_40784': { path: 'res/new/thumb/card_ico_40784.png', w: 82, h: 82 },
		'card_ico_40784_3': { path: 'res/new/thumb/card_ico_40784_3.png', w: 82, h: 82 },
		'card_ico_12405': { path: 'res/new/thumb/card_ico_12405.png', w: 82, h: 82 },
		'card_ico_12405_3': { path: 'res/new/thumb/card_ico_12405_3.png', w: 82, h: 82 },
		'card_ico_12406': { path: 'res/new/thumb/card_ico_12406.png', w: 82, h: 82 },
		'card_ico_12406_3': { path: 'res/new/thumb/card_ico_12406_3.png', w: 82, h: 82 },
		'card_ico_12404': { path: 'res/new/thumb/card_ico_12404.png', w: 82, h: 82 },
		'card_ico_12404_3': { path: 'res/new/thumb/card_ico_12404_3.png', w: 82, h: 82 },
		'card_ico_12399': { path: 'res/new/thumb/card_ico_12399.png', w: 82, h: 82 },
		'card_ico_12399_3': { path: 'res/new/thumb/card_ico_12399_3.png', w: 82, h: 82 },
		'card_ico_12400': { path: 'res/new/thumb/card_ico_12400.png', w: 82, h: 82 },
		'card_ico_12400_3': { path: 'res/new/thumb/card_ico_12400_3.png', w: 82, h: 82 },
		'card_ico_12401': { path: 'res/new/thumb/card_ico_12401.png', w: 82, h: 82 },
		'card_ico_12401_3': { path: 'res/new/thumb/card_ico_12401_3.png', w: 82, h: 82 },
		'card_ico_12402': { path: 'res/new/thumb/card_ico_12402.png', w: 82, h: 82 },
		'card_ico_12402_3': { path: 'res/new/thumb/card_ico_12402_3.png', w: 82, h: 82 },
		'card_ico_12403': { path: 'res/new/thumb/card_ico_12403.png', w: 82, h: 82 },
		'card_ico_12403_3': { path: 'res/new/thumb/card_ico_12403_3.png', w: 82, h: 82 },
		'card_ico_12397': { path: 'res/new/thumb/card_ico_12397.png', w: 82, h: 82 },
		'card_ico_12397_3': { path: 'res/new/thumb/card_ico_12397_3.png', w: 82, h: 82 },
		'card_ico_12398': { path: 'res/new/thumb/card_ico_12398.png', w: 82, h: 82 },
		'card_ico_12398_3': { path: 'res/new/thumb/card_ico_12398_3.png', w: 82, h: 82 },
		'card_ico_30608': { path: 'res/new/thumb/card_ico_30608.png', w: 82, h: 82 },
		'card_ico_30608_3': { path: 'res/new/thumb/card_ico_30608_3.png', w: 82, h: 82 },
		'card_ico_21181': { path: 'res/new/thumb/card_ico_21181.png', w: 82, h: 82 },
		'card_ico_21181_3': { path: 'res/new/thumb/card_ico_21181_3.png', w: 82, h: 82 },
		'card_ico_21182': { path: 'res/new/thumb/card_ico_21182.png', w: 82, h: 82 },
		'card_ico_21182_3': { path: 'res/new/thumb/card_ico_21182_3.png', w: 82, h: 82 },
		'card_ico_12395': { path: 'res/new/thumb/card_ico_12395.png', w: 82, h: 82 },
		'card_ico_12395_3': { path: 'res/new/thumb/card_ico_12395_3.png', w: 82, h: 82 },
		'card_ico_12396': { path: 'res/new/thumb/card_ico_12396.png', w: 82, h: 82 },
		'card_ico_12396_3': { path: 'res/new/thumb/card_ico_12396_3.png', w: 82, h: 82 },
		'card_ico_21180': { path: 'res/new/thumb/card_ico_21180.png', w: 82, h: 82 },
		'card_ico_21180_3': { path: 'res/new/thumb/card_ico_21180_3.png', w: 82, h: 82 },
		'card_ico_21179': { path: 'res/new/thumb/card_ico_21179.png', w: 82, h: 82 },
		'card_ico_21179_3': { path: 'res/new/thumb/card_ico_21179_3.png', w: 82, h: 82 },
		'card_ico_12393': { path: 'res/new/thumb/card_ico_12393.png', w: 82, h: 82 },
		'card_ico_12393_3': { path: 'res/new/thumb/card_ico_12393_3.png', w: 82, h: 82 },
		'card_ico_12394': { path: 'res/new/thumb/card_ico_12394.png', w: 82, h: 82 },
		'card_ico_12394_3': { path: 'res/new/thumb/card_ico_12394_3.png', w: 82, h: 82 },
		'card_ico_12392_3': { path: 'res/new/thumb/card_ico_12392_3.png', w: 82, h: 82 },
		'card_ico_12392': { path: 'res/new/thumb/card_ico_12392.png', w: 82, h: 82 },
		'card_ico_21178_3': { path: 'res/new/thumb/card_ico_21178_3.png', w: 82, h: 82 },
		'card_ico_21178': { path: 'res/new/thumb/card_ico_21178.png', w: 82, h: 82 },
		'card_ico_21176': { path: 'res/new/thumb/card_ico_21176.png', w: 82, h: 82 },
		'card_ico_21176_3': { path: 'res/new/thumb/card_ico_21176_3.png', w: 82, h: 82 },
		'card_ico_21177': { path: 'res/new/thumb/card_ico_21177.png', w: 82, h: 82 },
		'card_ico_21177_3': { path: 'res/new/thumb/card_ico_21177_3.png', w: 82, h: 82 },
		'card_ico_30607': { path: 'res/new/thumb/card_ico_30607.png', w: 82, h: 82 },
		'card_ico_30607_3': { path: 'res/new/thumb/card_ico_30607_3.png', w: 82, h: 82 },
		'card_ico_12389': { path: 'res/new/thumb/card_ico_12389.png', w: 82, h: 82 },
		'card_ico_12389_3': { path: 'res/new/thumb/card_ico_12389_3.png', w: 82, h: 82 },
		'card_ico_12390': { path: 'res/new/thumb/card_ico_12390.png', w: 82, h: 82 },
		'card_ico_12390_3': { path: 'res/new/thumb/card_ico_12390_3.png', w: 82, h: 82 },
		'card_ico_40783': { path: 'res/new/thumb/card_ico_40783.png', w: 82, h: 82 },
		'card_ico_40783_3': { path: 'res/new/thumb/card_ico_40783_3.png', w: 82, h: 82 },
		'card_ico_12391': { path: 'res/new/thumb/card_ico_12391.png', w: 82, h: 82 },
		'card_ico_12391_3': { path: 'res/new/thumb/card_ico_12391_3.png', w: 82, h: 82 },
		'card_ico_40782': { path: 'res/new/thumb/card_ico_40782.png', w: 82, h: 82 },
		'card_ico_40782_3': { path: 'res/new/thumb/card_ico_40782_3.png', w: 82, h: 82 },
		'card_ico_12388': { path: 'res/new/thumb/card_ico_12388.png', w: 82, h: 82 },
		'card_ico_12388_3': { path: 'res/new/thumb/card_ico_12388_3.png', w: 82, h: 82 },
		'card_ico_12387': { path: 'res/new/thumb/card_ico_12387.png', w: 82, h: 82 },
		'card_ico_12387_3': { path: 'res/new/thumb/card_ico_12387_3.png', w: 82, h: 82 },
		'card_ico_12386': { path: 'res/new/thumb/card_ico_12386.png', w: 82, h: 82 },
		'card_ico_12386_3': { path: 'res/new/thumb/card_ico_12386_3.png', w: 82, h: 82 },
		'card_ico_12385': { path: 'res/new/thumb/card_ico_12385.png', w: 82, h: 82 },
		'card_ico_12385_3': { path: 'res/new/thumb/card_ico_12385_3.png', w: 82, h: 82 },
		'card_ico_12384': { path: 'res/new/thumb/card_ico_12384.png', w: 82, h: 82 },
		'card_ico_12384_3': { path: 'res/new/thumb/card_ico_12384_3.png', w: 82, h: 82 },
		'card_ico_30606': { path: 'res/new/thumb/card_ico_30606.png', w: 82, h: 82 },
		'card_ico_30606_3': { path: 'res/new/thumb/card_ico_30606_3.png', w: 82, h: 82 },
		'card_ico_12382': { path: 'res/new/thumb/card_ico_12382.png', w: 82, h: 82 },
		'card_ico_12382_3': { path: 'res/new/thumb/card_ico_12382_3.png', w: 82, h: 82 },
		'card_ico_40781': { path: 'res/new/thumb/card_ico_40781.png', w: 82, h: 82 },
		'card_ico_40781_3': { path: 'res/new/thumb/card_ico_40781_3.png', w: 82, h: 82 },
		'card_ico_21174': { path: 'res/new/thumb/card_ico_21174.png', w: 82, h: 82 },
		'card_ico_21174_3': { path: 'res/new/thumb/card_ico_21174_3.png', w: 82, h: 82 },
		'card_ico_12383': { path: 'res/new/thumb/card_ico_12383.png', w: 82, h: 82 },
		'card_ico_12383_3': { path: 'res/new/thumb/card_ico_12383_3.png', w: 82, h: 82 },
		'card_ico_21175': { path: 'res/new/thumb/card_ico_21175.png', w: 82, h: 82 },
		'card_ico_21175_3': { path: 'res/new/thumb/card_ico_21175_3.png', w: 82, h: 82 },
		'card_ico_30598': { path: 'res/new/thumb/card_ico_30598.png', w: 82, h: 82 },
		'card_ico_30598_3': { path: 'res/new/thumb/card_ico_30598_3.png', w: 82, h: 82 },
		'card_ico_30599': { path: 'res/new/thumb/card_ico_30599.png', w: 82, h: 82 },
		'card_ico_30599_3': { path: 'res/new/thumb/card_ico_30599_3.png', w: 82, h: 82 },
		'card_ico_30600': { path: 'res/new/thumb/card_ico_30600.png', w: 82, h: 82 },
		'card_ico_30600_3': { path: 'res/new/thumb/card_ico_30600_3.png', w: 82, h: 82 },
		'card_ico_30601': { path: 'res/new/thumb/card_ico_30601.png', w: 82, h: 82 },
		'card_ico_30601_3': { path: 'res/new/thumb/card_ico_30601_3.png', w: 82, h: 82 },
		'card_ico_30602': { path: 'res/new/thumb/card_ico_30602.png', w: 82, h: 82 },
		'card_ico_30602_3': { path: 'res/new/thumb/card_ico_30602_3.png', w: 82, h: 82 },
		'card_ico_30603': { path: 'res/new/thumb/card_ico_30603.png', w: 82, h: 82 },
		'card_ico_30603_3': { path: 'res/new/thumb/card_ico_30603_3.png', w: 82, h: 82 },
		'card_ico_30604': { path: 'res/new/thumb/card_ico_30604.png', w: 82, h: 82 },
		'card_ico_30604_3': { path: 'res/new/thumb/card_ico_30604_3.png', w: 82, h: 82 },
		'card_ico_30605': { path: 'res/new/thumb/card_ico_30605.png', w: 82, h: 82 },
		'card_ico_30605_3': { path: 'res/new/thumb/card_ico_30605_3.png', w: 82, h: 82 },
		'card_ico_21172': { path: 'res/new/thumb/card_ico_21172.png', w: 82, h: 82 },
		'card_ico_21172_3': { path: 'res/new/thumb/card_ico_21172_3.png', w: 82, h: 82 },
		'card_ico_21173': { path: 'res/new/thumb/card_ico_21173.png', w: 82, h: 82 },
		'card_ico_21173_3': { path: 'res/new/thumb/card_ico_21173_3.png', w: 82, h: 82 },
		'card_ico_12377': { path: 'res/new/thumb/card_ico_12377.png', w: 82, h: 82 },
		'card_ico_12377_3': { path: 'res/new/thumb/card_ico_12377_3.png', w: 82, h: 82 },
		'card_ico_12378': { path: 'res/new/thumb/card_ico_12378.png', w: 82, h: 82 },
		'card_ico_12378_3': { path: 'res/new/thumb/card_ico_12378_3.png', w: 82, h: 82 },
		'card_ico_12379': { path: 'res/new/thumb/card_ico_12379.png', w: 82, h: 82 },
		'card_ico_12379_3': { path: 'res/new/thumb/card_ico_12379_3.png', w: 82, h: 82 },
		'card_ico_12380': { path: 'res/new/thumb/card_ico_12380.png', w: 82, h: 82 },
		'card_ico_12380_3': { path: 'res/new/thumb/card_ico_12380_3.png', w: 82, h: 82 },
		'card_ico_12381': { path: 'res/new/thumb/card_ico_12381.png', w: 82, h: 82 },
		'card_ico_12381_3': { path: 'res/new/thumb/card_ico_12381_3.png', w: 82, h: 82 },
		'card_ico_12371': { path: 'res/new/thumb/card_ico_12371.png', w: 82, h: 82 },
		'card_ico_12371_3': { path: 'res/new/thumb/card_ico_12371_3.png', w: 82, h: 82 },
		'card_ico_12372': { path: 'res/new/thumb/card_ico_12372.png', w: 82, h: 82 },
		'card_ico_12372_3': { path: 'res/new/thumb/card_ico_12372_3.png', w: 82, h: 82 },
		'card_ico_12373': { path: 'res/new/thumb/card_ico_12373.png', w: 82, h: 82 },
		'card_ico_12373_3': { path: 'res/new/thumb/card_ico_12373_3.png', w: 82, h: 82 },
		'card_ico_12374': { path: 'res/new/thumb/card_ico_12374.png', w: 82, h: 82 },
		'card_ico_12374_3': { path: 'res/new/thumb/card_ico_12374_3.png', w: 82, h: 82 },
		'card_ico_12375': { path: 'res/new/thumb/card_ico_12375.png', w: 82, h: 82 },
		'card_ico_12375_3': { path: 'res/new/thumb/card_ico_12375_3.png', w: 82, h: 82 },
		'card_ico_12376': { path: 'res/new/thumb/card_ico_12376.png', w: 82, h: 82 },
		'card_ico_12376_3': { path: 'res/new/thumb/card_ico_12376_3.png', w: 82, h: 82 },
		'card_ico_12370': { path: 'res/new/thumb/card_ico_12370.png', w: 82, h: 82 },
		'card_ico_12370_3': { path: 'res/new/thumb/card_ico_12370_3.png', w: 82, h: 82 },
		'card_ico_12369': { path: 'res/new/thumb/card_ico_12369.png', w: 82, h: 82 },
		'card_ico_12369_3': { path: 'res/new/thumb/card_ico_12369_3.png', w: 82, h: 82 },
		'card_ico_12368': { path: 'res/new/thumb/card_ico_12368.png', w: 82, h: 82 },
		'card_ico_12368_3': { path: 'res/new/thumb/card_ico_12368_3.png', w: 82, h: 82 },
		'card_ico_12367': { path: 'res/new/thumb/card_ico_12367.png', w: 82, h: 82 },
		'card_ico_12367_3': { path: 'res/new/thumb/card_ico_12367_3.png', w: 82, h: 82 },
		'card_ico_12366': { path: 'res/new/thumb/card_ico_12366.png', w: 82, h: 82 },
		'card_ico_12366_3': { path: 'res/new/thumb/card_ico_12366_3.png', w: 82, h: 82 },
		'card_ico_40749': { path: 'res/new/thumb/card_ico_40749.png', w: 82, h: 82 },
		'card_ico_40749_3': { path: 'res/new/thumb/card_ico_40749_3.png', w: 82, h: 82 },
		'card_ico_12346': { path: 'res/new/thumb/card_ico_12346.png', w: 82, h: 82 },
		'card_ico_12346_3': { path: 'res/new/thumb/card_ico_12346_3.png', w: 82, h: 82 },
		'card_ico_12347': { path: 'res/new/thumb/card_ico_12347.png', w: 82, h: 82 },
		'card_ico_12347_3': { path: 'res/new/thumb/card_ico_12347_3.png', w: 82, h: 82 },
		'card_ico_40750': { path: 'res/new/thumb/card_ico_40750.png', w: 82, h: 82 },
		'card_ico_40750_3': { path: 'res/new/thumb/card_ico_40750_3.png', w: 82, h: 82 },
		'card_ico_12348': { path: 'res/new/thumb/card_ico_12348.png', w: 82, h: 82 },
		'card_ico_12348_3': { path: 'res/new/thumb/card_ico_12348_3.png', w: 82, h: 82 },
		'card_ico_21150': { path: 'res/new/thumb/card_ico_21150.png', w: 82, h: 82 },
		'card_ico_21150_3': { path: 'res/new/thumb/card_ico_21150_3.png', w: 82, h: 82 },
		'card_ico_40751': { path: 'res/new/thumb/card_ico_40751.png', w: 82, h: 82 },
		'card_ico_40751_3': { path: 'res/new/thumb/card_ico_40751_3.png', w: 82, h: 82 },
		'card_ico_21199': { path: 'res/new/thumb/card_ico_21199.png', w: 82, h: 82 },
		'card_ico_21199_3': { path: 'res/new/thumb/card_ico_21199_3.png', w: 82, h: 82 },
		'card_ico_21200': { path: 'res/new/thumb/card_ico_21200.png', w: 82, h: 82 },
		'card_ico_21200_3': { path: 'res/new/thumb/card_ico_21200_3.png', w: 82, h: 82 },
		'card_ico_40811': { path: 'res/new/thumb/card_ico_40811.png', w: 82, h: 82 },
		'card_ico_40811_3': { path: 'res/new/thumb/card_ico_40811_3.png', w: 82, h: 82 },
		'card_ico_40812': { path: 'res/new/thumb/card_ico_40812.png', w: 82, h: 82 },
		'card_ico_40812_3': { path: 'res/new/thumb/card_ico_40812_3.png', w: 82, h: 82 },
		'card_ico_12439': { path: 'res/new/thumb/card_ico_12439.png', w: 82, h: 82 },
		'card_ico_12439_3': { path: 'res/new/thumb/card_ico_12439_3.png', w: 82, h: 82 },
		'card_ico_12440': { path: 'res/new/thumb/card_ico_12440.png', w: 82, h: 82 },
		'card_ico_12440_3': { path: 'res/new/thumb/card_ico_12440_3.png', w: 82, h: 82 },
		'card_ico_12441': { path: 'res/new/thumb/card_ico_12441.png', w: 82, h: 82 },
		'card_ico_12441_3': { path: 'res/new/thumb/card_ico_12441_3.png', w: 82, h: 82 },
		'card_ico_21201': { path: 'res/new/thumb/card_ico_21201.png', w: 82, h: 82 },
		'card_ico_21201_3': { path: 'res/new/thumb/card_ico_21201_3.png', w: 82, h: 82 },
		'card_ico_30616': { path: 'res/new/thumb/card_ico_30616.png', w: 82, h: 82 },
		'card_ico_30616_3': { path: 'res/new/thumb/card_ico_30616_3.png', w: 82, h: 82 },
		'card_ico_40813': { path: 'res/new/thumb/card_ico_40813.png', w: 82, h: 82 },
		'card_ico_40813_3': { path: 'res/new/thumb/card_ico_40813_3.png', w: 82, h: 82 },
		'card_ico_40814': { path: 'res/new/thumb/card_ico_40814.png', w: 82, h: 82 },
		'card_ico_40814_3': { path: 'res/new/thumb/card_ico_40814_3.png', w: 82, h: 82 },
		'card_ico_40815': { path: 'res/new/thumb/card_ico_40815.png', w: 82, h: 82 },
		'card_ico_40815_3': { path: 'res/new/thumb/card_ico_40815_3.png', w: 82, h: 82 },
		'card_ico_21202': { path: 'res/new/thumb/card_ico_21202.png', w: 82, h: 82 },
		'card_ico_21202_3': { path: 'res/new/thumb/card_ico_21202_3.png', w: 82, h: 82 },
		'card_ico_30617': { path: 'res/new/thumb/card_ico_30617.png', w: 82, h: 82 },
		'card_ico_30617_3': { path: 'res/new/thumb/card_ico_30617_3.png', w: 82, h: 82 },
		'card_ico_40752': { path: 'res/new/thumb/card_ico_40752.png', w: 82, h: 82 },
		'card_ico_40752_3': { path: 'res/new/thumb/card_ico_40752_3.png', w: 82, h: 82 },
		'card_ico_40753': { path: 'res/new/thumb/card_ico_40753.png', w: 82, h: 82 },
		'card_ico_40753_3': { path: 'res/new/thumb/card_ico_40753_3.png', w: 82, h: 82 },
		'card_ico_40754': { path: 'res/new/thumb/card_ico_40754.png', w: 82, h: 82 },
		'card_ico_40754_3': { path: 'res/new/thumb/card_ico_40754_3.png', w: 82, h: 82 },
		'card_ico_12349': { path: 'res/new/thumb/card_ico_12349.png', w: 82, h: 82 },
		'card_ico_12349_3': { path: 'res/new/thumb/card_ico_12349_3.png', w: 82, h: 82 },
		'card_ico_12350': { path: 'res/new/thumb/card_ico_12350.png', w: 82, h: 82 },
		'card_ico_12350_3': { path: 'res/new/thumb/card_ico_12350_3.png', w: 82, h: 82 },
		'card_ico_12351': { path: 'res/new/thumb/card_ico_12351.png', w: 82, h: 82 },
		'card_ico_12351_3': { path: 'res/new/thumb/card_ico_12351_3.png', w: 82, h: 82 },
		'card_ico_12352': { path: 'res/new/thumb/card_ico_12352.png', w: 82, h: 82 },
		'card_ico_12352_3': { path: 'res/new/thumb/card_ico_12352_3.png', w: 82, h: 82 },
		'card_ico_12353': { path: 'res/new/thumb/card_ico_12353.png', w: 82, h: 82 },
		'card_ico_12353_3': { path: 'res/new/thumb/card_ico_12353_3.png', w: 82, h: 82 },
		'card_ico_12354': { path: 'res/new/thumb/card_ico_12354.png', w: 82, h: 82 },
		'card_ico_12354_3': { path: 'res/new/thumb/card_ico_12354_3.png', w: 82, h: 82 },
		'card_ico_12355': { path: 'res/new/thumb/card_ico_12355.png', w: 82, h: 82 },
		'card_ico_12355_3': { path: 'res/new/thumb/card_ico_12355_3.png', w: 82, h: 82 },
		'card_ico_12356': { path: 'res/new/thumb/card_ico_12356.png', w: 82, h: 82 },
		'card_ico_12356_3': { path: 'res/new/thumb/card_ico_12356_3.png', w: 82, h: 82 },
		'card_ico_12357': { path: 'res/new/thumb/card_ico_12357.png', w: 82, h: 82 },
		'card_ico_12357_3': { path: 'res/new/thumb/card_ico_12357_3.png', w: 82, h: 82 },
		'card_ico_12358': { path: 'res/new/thumb/card_ico_12358.png', w: 82, h: 82 },
		'card_ico_12358_3': { path: 'res/new/thumb/card_ico_12358_3.png', w: 82, h: 82 },
		'card_ico_12359': { path: 'res/new/thumb/card_ico_12359.png', w: 82, h: 82 },
		'card_ico_12359_3': { path: 'res/new/thumb/card_ico_12359_3.png', w: 82, h: 82 },
		'card_ico_40767': { path: 'res/new/thumb/card_ico_40767.png', w: 82, h: 82 },
		'card_ico_40767_3': { path: 'res/new/thumb/card_ico_40767_3.png', w: 82, h: 82 },
		'card_ico_40768': { path: 'res/new/thumb/card_ico_40768.png', w: 82, h: 82 },
		'card_ico_40768_3': { path: 'res/new/thumb/card_ico_40768_3.png', w: 82, h: 82 },
		'card_ico_40769': { path: 'res/new/thumb/card_ico_40769.png', w: 82, h: 82 },
		'card_ico_40769_3': { path: 'res/new/thumb/card_ico_40769_3.png', w: 82, h: 82 },
		'card_ico_40770': { path: 'res/new/thumb/card_ico_40770.png', w: 82, h: 82 },
		'card_ico_40770_3': { path: 'res/new/thumb/card_ico_40770_3.png', w: 82, h: 82 },
		'card_ico_40771': { path: 'res/new/thumb/card_ico_40771.png', w: 82, h: 82 },
		'card_ico_40771_3': { path: 'res/new/thumb/card_ico_40771_3.png', w: 82, h: 82 },
		'card_ico_40772': { path: 'res/new/thumb/card_ico_40772.png', w: 82, h: 82 },
		'card_ico_40772_3': { path: 'res/new/thumb/card_ico_40772_3.png', w: 82, h: 82 },
		'card_ico_40773': { path: 'res/new/thumb/card_ico_40773.png', w: 82, h: 82 },
		'card_ico_40773_3': { path: 'res/new/thumb/card_ico_40773_3.png', w: 82, h: 82 },
		'card_ico_21165': { path: 'res/new/thumb/card_ico_21165.png', w: 82, h: 82 },
		'card_ico_21165_3': { path: 'res/new/thumb/card_ico_21165_3.png', w: 82, h: 82 },
		'card_ico_21166': { path: 'res/new/thumb/card_ico_21166.png', w: 82, h: 82 },
		'card_ico_21166_3': { path: 'res/new/thumb/card_ico_21166_3.png', w: 82, h: 82 },
		'card_ico_12360': { path: 'res/new/thumb/card_ico_12360.png', w: 82, h: 82 },
		'card_ico_12360_3': { path: 'res/new/thumb/card_ico_12360_3.png', w: 82, h: 82 },
		'card_ico_21167': { path: 'res/new/thumb/card_ico_21167.png', w: 82, h: 82 },
		'card_ico_21167_3': { path: 'res/new/thumb/card_ico_21167_3.png', w: 82, h: 82 },
		'card_ico_40774': { path: 'res/new/thumb/card_ico_40774.png', w: 82, h: 82 },
		'card_ico_40774_3': { path: 'res/new/thumb/card_ico_40774_3.png', w: 82, h: 82 },
		'card_ico_40775': { path: 'res/new/thumb/card_ico_40775.png', w: 82, h: 82 },
		'card_ico_40775_3': { path: 'res/new/thumb/card_ico_40775_3.png', w: 82, h: 82 },
		'card_ico_12361': { path: 'res/new/thumb/card_ico_12361.png', w: 82, h: 82 },
		'card_ico_12361_3': { path: 'res/new/thumb/card_ico_12361_3.png', w: 82, h: 82 },
		'card_ico_12362': { path: 'res/new/thumb/card_ico_12362.png', w: 82, h: 82 },
		'card_ico_12362_3': { path: 'res/new/thumb/card_ico_12362_3.png', w: 82, h: 82 },
		'card_ico_21168': { path: 'res/new/thumb/card_ico_21168.png', w: 82, h: 82 },
		'card_ico_21168_3': { path: 'res/new/thumb/card_ico_21168_3.png', w: 82, h: 82 },
		'card_ico_21169': { path: 'res/new/thumb/card_ico_21169.png', w: 82, h: 82 },
		'card_ico_21169_3': { path: 'res/new/thumb/card_ico_21169_3.png', w: 82, h: 82 },
		'card_ico_21170': { path: 'res/new/thumb/card_ico_21170.png', w: 82, h: 82 },
		'card_ico_21170_3': { path: 'res/new/thumb/card_ico_21170_3.png', w: 82, h: 82 },
		'card_ico_40776': { path: 'res/new/thumb/card_ico_40776.png', w: 82, h: 82 },
		'card_ico_40776_3': { path: 'res/new/thumb/card_ico_40776_3.png', w: 82, h: 82 },
		'card_ico_40777': { path: 'res/new/thumb/card_ico_40777.png', w: 82, h: 82 },
		'card_ico_40777_3': { path: 'res/new/thumb/card_ico_40777_3.png', w: 82, h: 82 },
		'card_ico_40778': { path: 'res/new/thumb/card_ico_40778.png', w: 82, h: 82 },
		'card_ico_40778_3': { path: 'res/new/thumb/card_ico_40778_3.png', w: 82, h: 82 },
		'card_ico_40779': { path: 'res/new/thumb/card_ico_40779.png', w: 82, h: 82 },
		'card_ico_40779_3': { path: 'res/new/thumb/card_ico_40779_3.png', w: 82, h: 82 },
		'card_ico_40780': { path: 'res/new/thumb/card_ico_40780.png', w: 82, h: 82 },
		'card_ico_40780_3': { path: 'res/new/thumb/card_ico_40780_3.png', w: 82, h: 82 },
		'card_ico_21171': { path: 'res/new/thumb/card_ico_21171.png', w: 82, h: 82 },
		'card_ico_21171_3': { path: 'res/new/thumb/card_ico_21171_3.png', w: 82, h: 82 },
		'card_ico_12363': { path: 'res/new/thumb/card_ico_12363.png', w: 82, h: 82 },
		'card_ico_12363_3': { path: 'res/new/thumb/card_ico_12363_3.png', w: 82, h: 82 },
		'card_ico_12364': { path: 'res/new/thumb/card_ico_12364.png', w: 82, h: 82 },
		'card_ico_12364_3': { path: 'res/new/thumb/card_ico_12364_3.png', w: 82, h: 82 },
		'card_ico_12365': { path: 'res/new/thumb/card_ico_12365.png', w: 82, h: 82 },
		'card_ico_12365_3': { path: 'res/new/thumb/card_ico_12365_3.png', w: 82, h: 82 },




		'card_ico_21151': { path: 'res/new/thumb/card_ico_21151.png', w: 82, h: 82 },
		'card_ico_21151_3': { path: 'res/new/thumb/card_ico_21151_3.png', w: 82, h: 82 },
		'card_ico_21152': { path: 'res/new/thumb/card_ico_21152.png', w: 82, h: 82 },
		'card_ico_21152_3': { path: 'res/new/thumb/card_ico_21152_3.png', w: 82, h: 82 },
		'card_ico_21153': { path: 'res/new/thumb/card_ico_21153.png', w: 82, h: 82 },
		'card_ico_21153_3': { path: 'res/new/thumb/card_ico_21153_3.png', w: 82, h: 82 },
		'card_ico_21154': { path: 'res/new/thumb/card_ico_21154.png', w: 82, h: 82 },
		'card_ico_21154_3': { path: 'res/new/thumb/card_ico_21154_3.png', w: 82, h: 82 },
		'card_ico_21155': { path: 'res/new/thumb/card_ico_21155.png', w: 82, h: 82 },
		'card_ico_21155_3': { path: 'res/new/thumb/card_ico_21155_3.png', w: 82, h: 82 },
		'card_ico_21156': { path: 'res/new/thumb/card_ico_21156.png', w: 82, h: 82 },
		'card_ico_21156_3': { path: 'res/new/thumb/card_ico_21156_3.png', w: 82, h: 82 },
		'card_ico_21157': { path: 'res/new/thumb/card_ico_21157.png', w: 82, h: 82 },
		'card_ico_21157_3': { path: 'res/new/thumb/card_ico_21157_3.png', w: 82, h: 82 },
		'card_ico_21158': { path: 'res/new/thumb/card_ico_21158.png', w: 82, h: 82 },
		'card_ico_21158_3': { path: 'res/new/thumb/card_ico_21158_3.png', w: 82, h: 82 },
		'card_ico_21159': { path: 'res/new/thumb/card_ico_21159.png', w: 82, h: 82 },
		'card_ico_21159_3': { path: 'res/new/thumb/card_ico_21159_3.png', w: 82, h: 82 },
		'card_ico_21160': { path: 'res/new/thumb/card_ico_21160.png', w: 82, h: 82 },
		'card_ico_21160_3': { path: 'res/new/thumb/card_ico_21160_3.png', w: 82, h: 82 },
		'card_ico_21161': { path: 'res/new/thumb/card_ico_21161.png', w: 82, h: 82 },
		'card_ico_21161_3': { path: 'res/new/thumb/card_ico_21161_3.png', w: 82, h: 82 },
		'card_ico_21162': { path: 'res/new/thumb/card_ico_21162.png', w: 82, h: 82 },
		'card_ico_21162_3': { path: 'res/new/thumb/card_ico_21162_3.png', w: 82, h: 82 },
		'card_ico_21163': { path: 'res/new/thumb/card_ico_21163.png', w: 82, h: 82 },
		'card_ico_21163_3': { path: 'res/new/thumb/card_ico_21163_3.png', w: 82, h: 82 },
		'card_ico_21164': { path: 'res/new/thumb/card_ico_21164.png', w: 82, h: 82 },
		'card_ico_21164_3': { path: 'res/new/thumb/card_ico_21164_3.png', w: 82, h: 82 },
		'card_ico_40755': { path: 'res/new/thumb/card_ico_40755.png', w: 82, h: 82 },
		'card_ico_40755_3': { path: 'res/new/thumb/card_ico_40755_3.png', w: 82, h: 82 },
		'card_ico_40756': { path: 'res/new/thumb/card_ico_40756.png', w: 82, h: 82 },
		'card_ico_40756_3': { path: 'res/new/thumb/card_ico_40756_3.png', w: 82, h: 82 },
		'card_ico_40757': { path: 'res/new/thumb/card_ico_40757.png', w: 82, h: 82 },
		'card_ico_40757_3': { path: 'res/new/thumb/card_ico_40757_3.png', w: 82, h: 82 },
		'card_ico_40758': { path: 'res/new/thumb/card_ico_40758.png', w: 82, h: 82 },
		'card_ico_40758_3': { path: 'res/new/thumb/card_ico_40758_3.png', w: 82, h: 82 },
		'card_ico_40759': { path: 'res/new/thumb/card_ico_40759.png', w: 82, h: 82 },
		'card_ico_40759_3': { path: 'res/new/thumb/card_ico_40759_3.png', w: 82, h: 82 },
		'card_ico_40760': { path: 'res/new/thumb/card_ico_40760.png', w: 82, h: 82 },
		'card_ico_40760_3': { path: 'res/new/thumb/card_ico_40760_3.png', w: 82, h: 82 },
		'card_ico_40761': { path: 'res/new/thumb/card_ico_40761.png', w: 82, h: 82 },
		'card_ico_40761_3': { path: 'res/new/thumb/card_ico_40761_3.png', w: 82, h: 82 },
		'card_ico_40762': { path: 'res/new/thumb/card_ico_40762.png', w: 82, h: 82 },
		'card_ico_40762_3': { path: 'res/new/thumb/card_ico_40762_3.png', w: 82, h: 82 },
		'card_ico_40763': { path: 'res/new/thumb/card_ico_40763.png', w: 82, h: 82 },
		'card_ico_40763_3': { path: 'res/new/thumb/card_ico_40763_3.png', w: 82, h: 82 },
		'card_ico_40764': { path: 'res/new/thumb/card_ico_40764.png', w: 82, h: 82 },
		'card_ico_40764_3': { path: 'res/new/thumb/card_ico_40764_3.png', w: 82, h: 82 },
		'card_ico_40765': { path: 'res/new/thumb/card_ico_40765.png', w: 82, h: 82 },
		'card_ico_40765_3': { path: 'res/new/thumb/card_ico_40765_3.png', w: 82, h: 82 },
		'card_ico_40766': { path: 'res/new/thumb/card_ico_40766.png', w: 82, h: 82 },
		'card_ico_40766_3': { path: 'res/new/thumb/card_ico_40766_3.png', w: 82, h: 82 },
		'card_ico_12341': { path: 'res/new/thumb/card_ico_12341.png', w: 82, h: 82 },
		'card_ico_12341_3': { path: 'res/new/thumb/card_ico_12341_3.png', w: 82, h: 82 },
		'card_ico_12342': { path: 'res/new/thumb/card_ico_12342.png', w: 82, h: 82 },
		'card_ico_12342_3': { path: 'res/new/thumb/card_ico_12342_3.png', w: 82, h: 82 },
		'card_ico_12343': { path: 'res/new/thumb/card_ico_12343.png', w: 82, h: 82 },
		'card_ico_12343_3': { path: 'res/new/thumb/card_ico_12343_3.png', w: 82, h: 82 },
		'card_ico_12344': { path: 'res/new/thumb/card_ico_12344.png', w: 82, h: 82 },
		'card_ico_12344_3': { path: 'res/new/thumb/card_ico_12344_3.png', w: 82, h: 82 },
		'card_ico_30597': { path: 'res/new/thumb/card_ico_30597.png', w: 82, h: 82 },
		'card_ico_30597_3': { path: 'res/new/thumb/card_ico_30597_3.png', w: 82, h: 82 },
		'card_ico_12345': { path: 'res/new/thumb/card_ico_12345.png', w: 82, h: 82 },
		'card_ico_12345_3': { path: 'res/new/thumb/card_ico_12345_3.png', w: 82, h: 82 },
		'card_ico_12331': { path: 'res/new/thumb/card_ico_12331.png', w: 82, h: 82 },
		'card_ico_12331_3': { path: 'res/new/thumb/card_ico_12331_3.png', w: 82, h: 82 },
		'card_ico_12332': { path: 'res/new/thumb/card_ico_12332.png', w: 82, h: 82 },
		'card_ico_12332_3': { path: 'res/new/thumb/card_ico_12332_3.png', w: 82, h: 82 },
		'card_ico_12333': { path: 'res/new/thumb/card_ico_12333.png', w: 82, h: 82 },
		'card_ico_12333_3': { path: 'res/new/thumb/card_ico_12333_3.png', w: 82, h: 82 },
		'card_ico_12334': { path: 'res/new/thumb/card_ico_12334.png', w: 82, h: 82 },
		'card_ico_12334_3': { path: 'res/new/thumb/card_ico_12334_3.png', w: 82, h: 82 },
		'card_ico_12335': { path: 'res/new/thumb/card_ico_12335.png', w: 82, h: 82 },
		'card_ico_12335_3': { path: 'res/new/thumb/card_ico_12335_3.png', w: 82, h: 82 },
		'card_ico_12336': { path: 'res/new/thumb/card_ico_12336.png', w: 82, h: 82 },
		'card_ico_12336_3': { path: 'res/new/thumb/card_ico_12336_3.png', w: 82, h: 82 },
		'card_ico_12337': { path: 'res/new/thumb/card_ico_12337.png', w: 82, h: 82 },
		'card_ico_12337_3': { path: 'res/new/thumb/card_ico_12337_3.png', w: 82, h: 82 },
		'card_ico_12338': { path: 'res/new/thumb/card_ico_12338.png', w: 82, h: 82 },
		'card_ico_12338_3': { path: 'res/new/thumb/card_ico_12338_3.png', w: 82, h: 82 },
		'card_ico_21142': { path: 'res/new/thumb/card_ico_21142.png', w: 82, h: 82 },
		'card_ico_21142_3': { path: 'res/new/thumb/card_ico_21142_3.png', w: 82, h: 82 },
		'card_ico_21143': { path: 'res/new/thumb/card_ico_21143.png', w: 82, h: 82 },
		'card_ico_21143_3': { path: 'res/new/thumb/card_ico_21143_3.png', w: 82, h: 82 },
		'card_ico_21144': { path: 'res/new/thumb/card_ico_21144.png', w: 82, h: 82 },
		'card_ico_21144_3': { path: 'res/new/thumb/card_ico_21144_3.png', w: 82, h: 82 },
		'card_ico_21145': { path: 'res/new/thumb/card_ico_21145.png', w: 82, h: 82 },
		'card_ico_21145_3': { path: 'res/new/thumb/card_ico_21145_3.png', w: 82, h: 82 },
		'card_ico_21146': { path: 'res/new/thumb/card_ico_21146.png', w: 82, h: 82 },
		'card_ico_21146_3': { path: 'res/new/thumb/card_ico_21146_3.png', w: 82, h: 82 },
		'card_ico_21147': { path: 'res/new/thumb/card_ico_21147.png', w: 82, h: 82 },
		'card_ico_21147_3': { path: 'res/new/thumb/card_ico_21147_3.png', w: 82, h: 82 },
		'card_ico_30594': { path: 'res/new/thumb/card_ico_30594.png', w: 82, h: 82 },
		'card_ico_30594_3': { path: 'res/new/thumb/card_ico_30594_3.png', w: 82, h: 82 },
		'card_ico_30595': { path: 'res/new/thumb/card_ico_30595.png', w: 82, h: 82 },
		'card_ico_30595_3': { path: 'res/new/thumb/card_ico_30595_3.png', w: 82, h: 82 },
		'card_ico_40733': { path: 'res/new/thumb/card_ico_40733.png', w: 82, h: 82 },
		'card_ico_40733_3': { path: 'res/new/thumb/card_ico_40733_3.png', w: 82, h: 82 },
		'card_ico_40734': { path: 'res/new/thumb/card_ico_40734.png', w: 82, h: 82 },
		'card_ico_40734_3': { path: 'res/new/thumb/card_ico_40734_3.png', w: 82, h: 82 },
		'card_ico_40735': { path: 'res/new/thumb/card_ico_40735.png', w: 82, h: 82 },
		'card_ico_40735_3': { path: 'res/new/thumb/card_ico_40735_3.png', w: 82, h: 82 },
		'card_ico_40736': { path: 'res/new/thumb/card_ico_40736.png', w: 82, h: 82 },
		'card_ico_40736_3': { path: 'res/new/thumb/card_ico_40736_3.png', w: 82, h: 82 },
		'card_ico_40737': { path: 'res/new/thumb/card_ico_40737.png', w: 82, h: 82 },
		'card_ico_40737_3': { path: 'res/new/thumb/card_ico_40737_3.png', w: 82, h: 82 },
		'card_ico_40738': { path: 'res/new/thumb/card_ico_40738.png', w: 82, h: 82 },
		'card_ico_40738_3': { path: 'res/new/thumb/card_ico_40738_3.png', w: 82, h: 82 },
		'card_ico_40739': { path: 'res/new/thumb/card_ico_40739.png', w: 82, h: 82 },
		'card_ico_40739_3': { path: 'res/new/thumb/card_ico_40739_3.png', w: 82, h: 82 },
		'card_ico_40740': { path: 'res/new/thumb/card_ico_40740.png', w: 82, h: 82 },
		'card_ico_40740_3': { path: 'res/new/thumb/card_ico_40740_3.png', w: 82, h: 82 },
		'card_ico_40741': { path: 'res/new/thumb/card_ico_40741.png', w: 82, h: 82 },
		'card_ico_40741_3': { path: 'res/new/thumb/card_ico_40741_3.png', w: 82, h: 82 },
		'card_ico_40742': { path: 'res/new/thumb/card_ico_40742.png', w: 82, h: 82 },
		'card_ico_40742_3': { path: 'res/new/thumb/card_ico_40742_3.png', w: 82, h: 82 },
		'card_ico_40743': { path: 'res/new/thumb/card_ico_40743.png', w: 82, h: 82 },
		'card_ico_40743_3': { path: 'res/new/thumb/card_ico_40743_3.png', w: 82, h: 82 },
		'card_ico_40744': { path: 'res/new/thumb/card_ico_40744.png', w: 82, h: 82 },
		'card_ico_40744_3': { path: 'res/new/thumb/card_ico_40744_3.png', w: 82, h: 82 },
		'card_ico_40745': { path: 'res/new/thumb/card_ico_40745.png', w: 82, h: 82 },
		'card_ico_40745_3': { path: 'res/new/thumb/card_ico_40745_3.png', w: 82, h: 82 },
		'card_ico_40746': { path: 'res/new/thumb/card_ico_40746.png', w: 82, h: 82 },
		'card_ico_40746_3': { path: 'res/new/thumb/card_ico_40746_3.png', w: 82, h: 82 },
		'card_ico_40747': { path: 'res/new/thumb/card_ico_40747.png', w: 82, h: 82 },
		'card_ico_40747_3': { path: 'res/new/thumb/card_ico_40747_3.png', w: 82, h: 82 },
		'card_ico_40748': { path: 'res/new/thumb/card_ico_40748.png', w: 82, h: 82 },
		'card_ico_40748_3': { path: 'res/new/thumb/card_ico_40748_3.png', w: 82, h: 82 },
		'card_ico_12339': { path: 'res/new/thumb/card_ico_12339.png', w: 82, h: 82 },
		'card_ico_12339_3': { path: 'res/new/thumb/card_ico_12339_3.png', w: 82, h: 82 },
		'card_ico_21148': { path: 'res/new/thumb/card_ico_21148.png', w: 82, h: 82 },
		'card_ico_21148_3': { path: 'res/new/thumb/card_ico_21148_3.png', w: 82, h: 82 },
		'card_ico_30596': { path: 'res/new/thumb/card_ico_30596.png', w: 82, h: 82 },
		'card_ico_30596_3': { path: 'res/new/thumb/card_ico_30596_3.png', w: 82, h: 82 },
		'card_ico_21149': { path: 'res/new/thumb/card_ico_21149.png', w: 82, h: 82 },
		'card_ico_21149_3': { path: 'res/new/thumb/card_ico_21149_3.png', w: 82, h: 82 },
		'card_ico_12340': { path: 'res/new/thumb/card_ico_12340.png', w: 82, h: 82 },
		'card_ico_12340_3': { path: 'res/new/thumb/card_ico_12340_3.png', w: 82, h: 82 },
		'img_icon_res1_s': { path: 'res/new/linh_thach_34.png', w: 34, h: 34 },
		'res_ico_1': { path: 'res/new/linh_thach_76.png', w: 76, h: 76 },
		'img_icon_res3_s': { path: 'res/new/linh_thach_vip_36.png', w: 32, h: 36 },
		'res_ico_3': { path: 'res/new/linh_thach_vip_76.png', w: 76, h: 76 },
		'img_icon_props_s7339': { path: 'res/new/linh_thach_vip_36.png', w: 32, h: 36 },
		'props_ico_7339': { path: 'res/new/linh_thach_vip_76.png', w: 76, h: 76 },
		'img_icon_props_s7114': { path: 'res/new/linh_thach_vip_36.png', w: 32, h: 36 },
		'props_ico_7114': { path: 'res/new/linh_thach_vip_76.png', w: 76, h: 76 },
		'card_back_0': { path: 'res/new/card_back_0.png', w: 267, h: 390 },
		'card_back_square_0': { path: 'res/new/card_back_square_0.png', w: 68, h: 68 },
		'card_ico_10001': { path: 'res/new/thumb/card_ico_10001.png', w: 82, h: 82 },
		'card_ico_10001_3': { path: 'res/new/thumb/card_ico_10001_3.png', w: 82, h: 82 },
		'card_ico_10004': { path: 'res/new/thumb/card_ico_10004.png', w: 82, h: 82 },
		'card_ico_10004_3': { path: 'res/new/thumb/card_ico_10004_3.png', w: 82, h: 82 },
		'card_ico_10006': { path: 'res/new/thumb/card_ico_10006.png', w: 82, h: 82 },
		'card_ico_10006_3': { path: 'res/new/thumb/card_ico_10006_3.png', w: 82, h: 82 },
		'card_ico_10120': { path: 'res/new/thumb/card_ico_10120.png', w: 82, h: 82 },
		'card_ico_10120_3': { path: 'res/new/thumb/card_ico_10120_3.png', w: 82, h: 82 },
		'card_ico_20566': { path: 'res/new/thumb/card_ico_20566.png', w: 82, h: 82 },
		'card_ico_20566_3': { path: 'res/new/thumb/card_ico_20566_3.png', w: 82, h: 82 },
		'card_ico_21134': { path: 'res/new/thumb/card_ico_21134.png', w: 82, h: 82 },
		'card_ico_21134_3': { path: 'res/new/thumb/card_ico_21134_3.png', w: 82, h: 82 },
		'card_ico_30074': { path: 'res/new/thumb/card_ico_30074.png', w: 82, h: 82 },
		'card_ico_30074_3': { path: 'res/new/thumb/card_ico_30074_3.png', w: 82, h: 82 },
		'card_ico_30244': { path: 'res/new/thumb/card_ico_30244.png', w: 82, h: 82 },
		'card_ico_30244_3': { path: 'res/new/thumb/card_ico_30244_3.png', w: 82, h: 82 },
		'card_ico_40718': { path: 'res/new/thumb/card_ico_40718.png', w: 82, h: 82 },
		'card_ico_40718_3': { path: 'res/new/thumb/card_ico_40718_3.png', w: 82, h: 82 },
		'card_ico_40725': { path: 'res/new/thumb/card_ico_40725.png', w: 82, h: 82 },
		'card_ico_40725_3': { path: 'res/new/thumb/card_ico_40725_3.png', w: 82, h: 82 },
		'card_ico_40726': { path: 'res/new/thumb/card_ico_40726.png', w: 82, h: 82 },
		'card_ico_40726_3': { path: 'res/new/thumb/card_ico_40726_3.png', w: 82, h: 82 },
		'card_ico_12313': { path: 'res/new/thumb/card_ico_12313.png', w: 82, h: 82 },
		'card_ico_12313_3': { path: 'res/new/thumb/card_ico_12313_3.png', w: 82, h: 82 },
		'card_ico_12314': { path: 'res/new/thumb/card_ico_12314.png', w: 82, h: 82 },
		'card_ico_12314_3': { path: 'res/new/thumb/card_ico_12314_3.png', w: 82, h: 82 },
		'card_ico_12315': { path: 'res/new/thumb/card_ico_12315.png', w: 82, h: 82 },
		'card_ico_12315_3': { path: 'res/new/thumb/card_ico_12315_3.png', w: 82, h: 82 },
		'card_ico_12316': { path: 'res/new/thumb/card_ico_12316.png', w: 82, h: 82 },
		'card_ico_12316_3': { path: 'res/new/thumb/card_ico_12316_3.png', w: 82, h: 82 },
		'card_ico_21135': { path: 'res/new/thumb/card_ico_21135.png', w: 82, h: 82 },
		'card_ico_21135_3': { path: 'res/new/thumb/card_ico_21135_3.png', w: 82, h: 82 },
		'card_ico_21136': { path: 'res/new/thumb/card_ico_21136.png', w: 82, h: 82 },
		'card_ico_21136_3': { path: 'res/new/thumb/card_ico_21136_3.png', w: 82, h: 82 },
		'card_ico_21137': { path: 'res/new/thumb/card_ico_21137.png', w: 82, h: 82 },
		'card_ico_21137_3': { path: 'res/new/thumb/card_ico_21137_3.png', w: 82, h: 82 },
		'card_ico_21138': { path: 'res/new/thumb/card_ico_21138.png', w: 82, h: 82 },
		'card_ico_21138_3': { path: 'res/new/thumb/card_ico_21138_3.png', w: 82, h: 82 },
		'card_ico_21139': { path: 'res/new/thumb/card_ico_21139.png', w: 82, h: 82 },
		'card_ico_21139_3': { path: 'res/new/thumb/card_ico_21139_3.png', w: 82, h: 82 },
		'card_ico_30592': { path: 'res/new/thumb/card_ico_30592.png', w: 82, h: 82 },
		'card_ico_30592_3': { path: 'res/new/thumb/card_ico_30592_3.png', w: 82, h: 82 },
		'card_ico_12317': { path: 'res/new/thumb/card_ico_12317.png', w: 82, h: 82 },
		'card_ico_12317_3': { path: 'res/new/thumb/card_ico_12317_3.png', w: 82, h: 82 },
		'card_ico_12318': { path: 'res/new/thumb/card_ico_12318.png', w: 82, h: 82 },
		'card_ico_12318_3': { path: 'res/new/thumb/card_ico_12318_3.png', w: 82, h: 82 },
		'card_ico_12319': { path: 'res/new/thumb/card_ico_12319.png', w: 82, h: 82 },
		'card_ico_12319_3': { path: 'res/new/thumb/card_ico_12319_3.png', w: 82, h: 82 },
		'card_ico_12320': { path: 'res/new/thumb/card_ico_12320.png', w: 82, h: 82 },
		'card_ico_12320_3': { path: 'res/new/thumb/card_ico_12320_3.png', w: 82, h: 82 },
		'card_ico_12321': { path: 'res/new/thumb/card_ico_12321.png', w: 82, h: 82 },
		'card_ico_12321_3': { path: 'res/new/thumb/card_ico_12321_3.png', w: 82, h: 82 },
		'card_ico_12322': { path: 'res/new/thumb/card_ico_12322.png', w: 82, h: 82 },
		'card_ico_12322_3': { path: 'res/new/thumb/card_ico_12322_3.png', w: 82, h: 82 },
		'card_ico_12323': { path: 'res/new/thumb/card_ico_12323.png', w: 82, h: 82 },
		'card_ico_12323_3': { path: 'res/new/thumb/card_ico_12323_3.png', w: 82, h: 82 },
		'card_ico_12324': { path: 'res/new/thumb/card_ico_12324.png', w: 82, h: 82 },
		'card_ico_12324_3': { path: 'res/new/thumb/card_ico_12324_3.png', w: 82, h: 82 },
		'card_ico_12325': { path: 'res/new/thumb/card_ico_12325.png', w: 82, h: 82 },
		'card_ico_12325_3': { path: 'res/new/thumb/card_ico_12325_3.png', w: 82, h: 82 },
		'card_ico_12326': { path: 'res/new/thumb/card_ico_12326.png', w: 82, h: 82 },
		'card_ico_12326_3': { path: 'res/new/thumb/card_ico_12326_3.png', w: 82, h: 82 },
		'card_ico_12327': { path: 'res/new/thumb/card_ico_12327.png', w: 82, h: 82 },
		'card_ico_12327_3': { path: 'res/new/thumb/card_ico_12327_3.png', w: 82, h: 82 },
		'card_ico_12328': { path: 'res/new/thumb/card_ico_12328.png', w: 82, h: 82 },
		'card_ico_12328_3': { path: 'res/new/thumb/card_ico_12328_3.png', w: 82, h: 82 },
		'card_ico_21140': { path: 'res/new/thumb/card_ico_21140.png', w: 82, h: 82 },
		'card_ico_21140_3': { path: 'res/new/thumb/card_ico_21140_3.png', w: 82, h: 82 },
		'card_ico_21141': { path: 'res/new/thumb/card_ico_21141.png', w: 82, h: 82 },
		'card_ico_21141_3': { path: 'res/new/thumb/card_ico_21141_3.png', w: 82, h: 82 },
		'card_ico_30593': { path: 'res/new/thumb/card_ico_30593.png', w: 82, h: 82 },
		'card_ico_30593_3': { path: 'res/new/thumb/card_ico_30593_3.png', w: 82, h: 82 },
		'card_ico_40727': { path: 'res/new/thumb/card_ico_40727.png', w: 82, h: 82 },
		'card_ico_40727_3': { path: 'res/new/thumb/card_ico_40727_3.png', w: 82, h: 82 },
		'card_ico_40728': { path: 'res/new/thumb/card_ico_40728.png', w: 82, h: 82 },
		'card_ico_40728_3': { path: 'res/new/thumb/card_ico_40728_3.png', w: 82, h: 82 },
		'card_ico_40729': { path: 'res/new/thumb/card_ico_40729.png', w: 82, h: 82 },
		'card_ico_40729_3': { path: 'res/new/thumb/card_ico_40729_3.png', w: 82, h: 82 },
		'card_ico_40730': { path: 'res/new/thumb/card_ico_40730.png', w: 82, h: 82 },
		'card_ico_40730_3': { path: 'res/new/thumb/card_ico_40730_3.png', w: 82, h: 82 },
		'card_ico_40731': { path: 'res/new/thumb/card_ico_40731.png', w: 82, h: 82 },
		'card_ico_40731_3': { path: 'res/new/thumb/card_ico_40731_3.png', w: 82, h: 82 },
		  'card_ico_12329': { path: 'res/new/thumb/card_ico_12329.png', w: 82, h: 82 },
  'card_ico_12329_3': { path: 'res/new/thumb/card_ico_12329_3.png', w: 82, h: 82 },
		'card_ico_40732': { path: 'res/new/thumb/card_ico_40732.png', w: 82, h: 82 },
		'card_ico_40732_3': { path: 'res/new/thumb/card_ico_40732_3.png', w: 82, h: 82 },
		'card_ico_12330': { path: 'res/new/thumb/card_ico_12330.png', w: 82, h: 82 },
		'card_ico_12330_3': { path: 'res/new/thumb/card_ico_12330_3.png', w: 82, h: 82 },
		'card_nature_01': { path: 'res/cards_img_1/card_nature_01.png', w: 48, h: 50 },
		'card_nature_02': { path: 'res/cards_img_1/card_nature_02.png', w: 48, h: 50 },
		'card_nature_03': { path: 'res/cards_img_1/card_nature_03.png', w: 48, h: 50 },
		'card_nature_04': { path: 'res/cards_img_1/card_nature_04.png', w: 48, h: 50 },
		'card_nature_05': { path: 'res/cards_img_1/card_nature_05.png', w: 48, h: 50 },
		'card_nature_06': { path: 'res/cards_img_1/card_nature_06.png', w: 48, h: 50 },
		'card_nature_07': { path: 'res/cards_img_1/card_nature_07.png', w: 48, h: 50 },
		'card_nature_magic': { path: 'res/cards_img_1/card_nature_magic.png', w: 48, h: 50 },
		'card_nature_trap': { path: 'res/cards_img_1/card_nature_trap.png', w: 48, h: 50 },
		'card_frame_bottom_link': { path: 'res/cards_img_1/card_frame_bottom_link.png', w: 246, h: 68 },
		'card_frame_bottom_magic': { path: 'res/cards_img_1/card_frame_bottom_magic.png', w: 246, h: 68 },
		'card_frame_bottom_monster': { path: 'res/cards_img_1/card_frame_bottom_monster.png', w: 246, h: 68 },
		'card_frame_bottom_trap': { path: 'res/cards_img_1/card_frame_bottom_trap.png', w: 246, h: 68 },
		'img_btn_exchange1': { path: 'res/new/img_btn_exchange1.png', w: 118, h: 118 },
		'img_btn_exchange2': { path: 'res/new/img_btn_exchange1.png', w: 118, h: 118 },
		'img_btn_exchange4': { path: 'res/new/img_btn_exchange1.png', w: 118, h: 118 }
	};
	global.CUSTOM_ICON_REPLACEMENTS = CUSTOM_ICON_REPLACEMENTS;
	R.CUSTOM_ICON_REPLACEMENTS = CUSTOM_ICON_REPLACEMENTS;

	function addFrames(frames, texture, owner) {
		for (var i = 0; i < frames.length; i++) {
			var f = frames[i];
			var customIcon = CUSTOM_ICON_REPLACEMENTS[f.name];
			var frame = null;
			if (customIcon) {
				var iconTex = cc.textureCache.getTextureForKey(customIcon.path) || cc.textureCache.addImage(customIcon.path);
				if (iconTex) {
					frame = new cc.SpriteFrame(iconTex, cc.rect(0, 0, customIcon.w, customIcon.h), false, cc.p(0, 0), cc.size(customIcon.w, customIcon.h));
					frame._textureLoaded = true;
				}
			}
			if (!frame) {
				/* Keep the packed atlas footprint as recorded in the SFB. Cocos'
				 * WebGL sprite path uses the rotated flag to swap the UV axes; doing
				 * that here as well samples the adjacent atlas entry. Canvas' own
				 * rotated-frame path performs the same conversion when needed. */
				var rect = cc.rect(f.x, f.y, f.w, f.h);
				frame = new cc.SpriteFrame(texture, rect, f.rotated,
							       cc.p(f.ox, f.oy),
							       cc.size(f.ow, f.oh));
			}
			cc.spriteFrameCache.addSpriteFrame(frame, f.name);
			if (owner) {
				(R.framesOf[owner] || (R.framesOf[owner] = [])).push(f.name);
				/* Which container would have this frame, kept even after the
				 * container is unloaded -- see awaitFrame. */
				var belongs = R.containerOf[owner];
				if (belongs) R.frameContainer[f.name] = belongs;
			}
			R.resolveFrame(f.name, frame);
		}
	}

	/* Frames are the one resource type that cannot share the texture's
	 * asynchronous update path. A Sprite created from a frame name holds a
	 * SpriteFrame object, not the atlas texture, so replacing a temporary
	 * texture never changes that sprite. Keep the short-lived wait list here
	 * and hand each already-created node the actual frame as soon as its .sfb
	 * index is registered. */
	/* A frame is usable only once its atlas pixels are actually there.
	 *
	 * Every "is it loaded?" test here used to ask whether the frame *object*
	 * was registered, and a frame outlives its pixels: an atlas a scene evicted
	 * (unloadLCRes), a container re-loaded while its .jpm fetch failed, a
	 * masked texture whose planes never landed -- each leaves a full set of
	 * frames in cc.spriteFrameCache pointing at a texture whose isLoaded() is
	 * false. Handed one of those, ccui.Scale9Sprite takes the not-loaded branch
	 * of updateWithSprite (UIScale9Sprite.js:866): it hides itself, returns
	 * early and never sets _originalSize. The node is invisible for the rest of
	 * the session -- the dialog frame box and its grey fill that go transparent
	 * some turns in, with the content still laid out and still tappable.
	 *
	 * A frame whose pixels are gone is as good as absent, so answer the same
	 * way for both and let the caller's wait path refetch the container. */
	function frameDrawable(frame) {
		if (!frame) return false;
		if (typeof frame.isJdzcBlank === 'function' &&
		    frame.isJdzcBlank()) return false;
		var tex = frame.getTexture ? frame.getTexture() : null;
		/* not a cocos frame: nothing to check, assume present */
		if (!tex || typeof tex.isLoaded !== 'function') return true;
		return tex.isLoaded();
	}

	R.isDrawableFrame = frameDrawable;

	function isBlankFrame(frame) {
		return !frameDrawable(frame);
	}

	R.awaitFrame = function (name, callback) {
		var frame = cc.spriteFrameCache.getSpriteFrame(name);
		if (!isBlankFrame(frame)) {
			callback(frame);
			return;
		}
		(R.frameWaiters[name] || (R.frameWaiters[name] = [])).push(callback);
		/* Nothing wants this frame, but something may be lying: a container
		 * marked loaded whose frames were dropped under it. Reload whatever
		 * is, so the node waiting here fills in now instead of at the next
		 * scene that happens to ask for that container again. Cheap -- the
		 * sweep only runs on a frame that really is missing. */
		/* The sweep only sees containers still in R.loaded. One that was
		 * unloaded outright is gone from it, and Lua's own bookkeeping still
		 * says its art is there, so nobody ever asks again and the node waits
		 * for a frame no one will fetch -- a frame box with no background
		 * for the rest of the session. Go straight to the container that
		 * registers this frame. */
		var source = R.frameContainer[name];
		/* loadContainer hands back the load already in flight, so asking again
		 * costs nothing -- and gating on R.inflight here was the only thing
		 * standing between a stalled load and its waiters: a container whose
		 * fetch never settled stayed "in flight", the sweep below never saw it
		 * (R.loaded is false, so framesMissing is never consulted) and every
		 * node waiting on its frames waited for the rest of the session. */
		if (source) R.loadContainer(source);
		for (var path in R.loaded) {
			if (R.framesMissing(path)) R.loadContainer(path);
		}
	};

	R.resolveFrame = function (name, frame) {
		var waiters = R.frameWaiters[name];
		if (!waiters) return;
		delete R.frameWaiters[name];
		for (var i = 0; i < waiters.length; i++) waiters[i](frame);
	};

	/* Register a decoded image under a container-entry name.
	 *
	 * The game asks for an entry's texture in the same breath as it asks for
	 * the container, so engine.js will already have handed out an empty
	 * cc.Texture2D under this name. Fill that object rather than replace it:
	 * whoever is holding it -- a CardSprite's frame, say -- gets the pixels
	 * and the "load" event that makes it redraw. */
	function cacheUnder(key, source) {
		var tex = cc.textureCache.getTextureForKey(key);
		var element = (source instanceof cc.Texture2D)
			? source.getHtmlElementObj() : source;
		var isOwnedCanvas = !!(element && element.__jdzcOwned);
		if (isOwnedCanvas) element.__jdzcKeepCanvas = true;

		try {
			if (!tex || tex.isLoaded() || !element) {
				cc.textureCache.cacheImage(key, source);
				tex = cc.textureCache.getTextureForKey(key);
			} else {
				tex.initWithElement(element);
				tex._textureLoaded = true;
				/* webgl uploads and dispatches; canvas sees itself as loaded and
				 * returns early, so nudge the listeners either way -- dispatchEvent
				 * clears them, so the second call is a no-op */
				tex.handleLoadedTexture();
				tex.dispatchEvent('load');
			}

			R.resolvePending(key);

			var aliases = [];
			if (/\.jpm$/.test(key)) aliases.push(key.replace(/\.jpm$/, '.jpg'));
			else if (/\.jpg$/.test(key)) aliases.push(key.replace(/\.jpg$/, '.jpm'));
			var baseKey = key.replace(/_3\.(jpm|jpg)$/, '.$1');
			if (baseKey !== key) {
				aliases.push(baseKey);
				if (/\.jpm$/.test(baseKey)) aliases.push(baseKey.replace(/\.jpm$/, '.jpg'));
				else if (/\.jpg$/.test(baseKey)) aliases.push(baseKey.replace(/\.jpg$/, '.jpm'));
			}
			var skinKey = key.replace(/\.(jpm|jpg)$/, '_3.$1');
			if (skinKey !== key) {
				aliases.push(skinKey);
				if (/\.jpm$/.test(skinKey)) aliases.push(skinKey.replace(/\.jpm$/, '.jpg'));
				else if (/\.jpg$/.test(skinKey)) aliases.push(skinKey.replace(/\.jpg$/, '.jpm'));
			}
			for (var ai = 0; ai < aliases.length; ai++) {
				var ak = aliases[ai];
				var existing = cc.textureCache.getTextureForKey(ak);
				if (tex) {
					if (existing && existing !== tex && !existing.isLoaded() && element) {
						try {
							existing.initWithElement(element);
							existing._textureLoaded = true;
							existing.handleLoadedTexture();
							existing.dispatchEvent('load');
							if (cc._renderType === cc.game.RENDER_TYPE_WEBGL && element instanceof HTMLCanvasElement) {
								existing._htmlElementObj = null;
							}
						} catch (e) {}
					}
					cc.textureCache._textures[ak] = tex;
					R.resolvePending(ak);
					R.announce(ak);
				}
			}
		} finally {
			if (isOwnedCanvas) element.__jdzcKeepCanvas = false;
			/* In WebGL mode, once uploaded to GPU texture, release the 2D canvas backing store to free RAM on iOS */
			if (cc._renderType === cc.game.RENDER_TYPE_WEBGL && cc.game._rendererInitialized) {
				if (element instanceof HTMLCanvasElement) {
					element.width = 0;
					element.height = 0;
					if (tex) tex._htmlElementObj = null;
				} else if (element && element._blobUrl) {
					revokeImgBlob(element);
				}
			}
		}

		return tex;
	}

	/* A texture that is standing in for one still downloading.
	 *
	 * No url: the renderer treats a rect wider than its texture as an error,
	 * and an empty one is zero by zero until the pixels land. Premultiplied,
	 * because that is what initWithElement will say once they do -- a sprite
	 * picks its blend function from the texture it is given and never looks
	 * again, so a placeholder that claims otherwise leaves every late-loading
	 * sprite blending the wrong way for the rest of the session. */
	function emptyTexture(key) {
		var tex = new cc.Texture2D();
		tex._hasPremultipliedAlpha = true;
		if (key) {
			var size = R.sizeOf(key);
			if (size && size[0] && size[1]) {
				tex._contentSize.width = size[0];
				tex._contentSize.height = size[1];
				tex._pixelsWide = size[0];
				tex._pixelsHigh = size[1];
				// Do NOT set _textureLoaded = true here, because when real pixels land,
				// cc.Texture2D needs to upload to WebGL and fire 'load' event.
			}
		}
		return tex;
	}

	R.emptyTexture = emptyTexture;

	function loadImage(url, timeoutMs) {
		return new Promise(function (resolve, reject) {
			var img = new Image();
			var settled = false;
			var timer = setTimeout(function () {
				if (settled) return;
				settled = true;
				reject(new Error('loadImage timeout ' + url));
			}, timeoutMs || 25000);
			img.onload = function () {
				if (settled) return;
				settled = true;
				clearTimeout(timer);
				resolve(img);
			};
			img.onerror = function () {
				if (settled) return;
				settled = true;
				clearTimeout(timer);
				reject(new Error('404 ' + url));
			};
			img.src = url;
		});
	}

	/* A colour plane and an alpha mask kept as two files -- the .jpm split
	 * in two. The tree ships res/jpg/<n>.jpg beside <n>_mask.png, and a
	 * DragonBones atlas the same way: <n>.png is the mask for the colour in
	 * <n>_ori.jpg. Drawn without the merge the mask is a white silhouette
	 * across the screen, which is what the battle used to look like.
	 *
	 * The texture comes back straight away and empty, the way the device
	 * answered from memory; the pixels land in that same object. */
	var maskedInflight = {};

	/* Exposed so cache evictions (removeTextureForKey) can drop the stale
	 * marker -- a removed-then-re-requested key must fetch again, or it
	 * would answer an empty placeholder forever. */
	R.maskedInflight = maskedInflight;

	R.maskedTexture = function (key, colourUrl, maskUrl) {
		var tex = cc.textureCache.getTextureForKey(key);
		if (!tex) {
			tex = emptyTexture(key);
			cc.textureCache._textures[key] = tex;
		}
		if ((tex.isLoaded && tex.isLoaded() && tex._isMaskedComposited) || maskedInflight[key]) return tex;

		maskedInflight[key] = withAtlasSlot(function () {
			return Promise.all([loadImage(colourUrl), loadImage(maskUrl)])
				.then(function (imgs) {
					var canvas = composite(imgs[0], imgs[1]);
					forget(imgs);
					return canvas;
				});
		})
			.then(function (canvas) {
				delete maskedInflight[key];
				var cTex = cacheUnder(key, canvas);
				cTex._isMaskedComposited = true;
				if (tex !== cTex) tex._isMaskedComposited = true;
			})
			.catch(function () {
				/* nothing beside it: the colour plane on its own */
				return loadImage(colourUrl).then(function (img) {
					delete maskedInflight[key];
					var cTex = cacheUnder(key, img);
					cTex._isMaskedComposited = true;
					if (tex !== cTex) tex._isMaskedComposited = true;
				}).catch(function (e) {
					delete maskedInflight[key];
					cc.log('[res] ' + key + ': ' + e);
				});
			});
		return tex;
	};

	R.loadMaskedTexture = function (key, colourUrl, maskUrl) {
		var tex = cc.textureCache.getTextureForKey(key);
		if (tex && tex.isLoaded && tex.isLoaded()) return Promise.resolve(tex);
		R.maskedTexture(key, colourUrl, maskUrl);
		return maskedInflight[key] ? maskedInflight[key].then(function () {
			return cc.textureCache.getTextureForKey(key);
		}) : Promise.resolve(cc.textureCache.getTextureForKey(key));
	};

	/* ------------------------------------------------------------------ *
	 * fetching
	 * ------------------------------------------------------------------ */

	function versionedUrl(url) {
		var v = (global.JDZC_CONFIG && global.JDZC_CONFIG.version) || '20261102v114500';
		if (!url || typeof url !== 'string') return url;
		return url + (url.indexOf('?') >= 0 ? '&' : '?') + 'v=' + v;
	}
	R.versionedUrl = versionedUrl;

	function fetchBuffer(url, timeoutMs) {
		var limit = timeoutMs || 25000;
		var controller = (typeof AbortController !== 'undefined') ? new AbortController() : null;
		var timerId = null;
		var fetchOpts = controller ? { signal: controller.signal } : undefined;
		var timeoutPromise = new Promise(function (_, reject) {
			timerId = setTimeout(function () {
				timerId = null;
				if (controller) {
					try { controller.abort(); } catch (e) {}
				}
				reject(new Error('fetch timeout ' + url));
			}, limit);
		});
		return Promise.race([
			fetch(versionedUrl(url), fetchOpts).then(function (r) {
				if (!r.ok) throw new Error(r.status + ' ' + url);
				return r.arrayBuffer();
			}),
			timeoutPromise
		]).then(function (buf) {
			if (timerId !== null) { clearTimeout(timerId); timerId = null; }
			return buf;
		}, function (err) {
			if (timerId !== null) { clearTimeout(timerId); timerId = null; }
			throw err;
		});
	}

	R.loadTexture = function (path, timeoutMs) {
		/* a loose image: res/jpg/foo.jpg, res/particle/bar.png, ... */
		var cleanPath = (typeof path === 'string') ? path.split('?')[0] : path;
		var tex = cc.textureCache.getTextureForKey(cleanPath) || cc.textureCache.getTextureForKey(path);
		if (tex) return Promise.resolve(tex);
		return new Promise(function (resolve) {
			var timer = setTimeout(function () { resolve(null); }, timeoutMs || 25000);
			var t = cc.textureCache.addImage(versionedUrl(R.base + cleanPath.replace(/^res\//, '')),
						 function (t) { clearTimeout(timer); resolve(t); });
			if (!t) { clearTimeout(timer); resolve(null); }
		});
	};

	/* Load one container. Resolves once every entry is in the caches; each
	 * entry is announced to Lua as it lands, which is what drives
	 * LoadingScene's chain. */
	R.loadContainer = function (path) {
		if (R.loaded[path] && !R.framesMissing(path)) {
			/* already resident: the game still expects the events */
			var names = R.entriesOf(path) || [];
			names.forEach(function (n) { R.announce(n); });
			return Promise.resolve(names);
		}
		/* loaded but empty-handed: fall through and load it again rather than
		 * re-announce a container whose frames are gone (see framesMissing). */
		delete R.loaded[path];
		if (R.inflight[path]) return R.inflight[path];

		var entries = R.entriesOf(path);
		if (!entries) {
			cc.log('[res] unknown container ' + path);
			return Promise.resolve([]);
		}
		/* remember which container owns each entry: unloadContainer needs it
		 * to mark this path stale, or a scene that unloads its art on exit
		 * would never see it again (the next load would only re-announce). */
		for (var ei = 0; ei < entries.length; ei++) R.containerOf[entries[ei]] = path;

		var dir = R.base + path.replace(/^res\//, '') + '/';
		var atlases = {};   /* base name -> texture */

		/* atlases first: the .sfb of a container needs its texture */
		var jpms = entries.filter(function (e) { return /\.jpm$/.test(e); });
		var maskedPairs = [];
		var maskedNames = {};
		entries.forEach(function (e) {
			if (/_ori\.jpg$/.test(e)) {
				var base = e.replace(/_ori\.jpg$/, '');
				var maskName = base + '.png';
				if (entries.indexOf(maskName) >= 0) {
					maskedPairs.push({ base: base, colour: e, mask: maskName });
					maskedNames[e] = true;
					maskedNames[maskName] = true;
				}
			}
		});
		var rest = entries.filter(function (e) { return !/\.jpm$/.test(e) && !maskedNames[e]; });

		var hasError = false;
		var p = Promise.all(jpms.map(function (name) {
			return withAtlasSlot(function () {
				return fetchBuffer(dir + name).then(function (buf) {
					var parts = splitJpm(buf);
					if (!parts[1]) {
						return loadBlob(parts[0]).then(function (img) {
							atlases[name.replace(/\.jpm$/, '')] = cacheUnder(name, img);
							R.resolvePending(name);
							R.announce(name);
						});
					}
					return Promise.all([loadBlob(parts[0]), loadBlob(parts[1])]).then(function (imgs) {
						var canvas = composite(imgs[0], imgs[1]);
						forget(imgs);
						atlases[name.replace(/\.jpm$/, '')] = cacheUnder(name, canvas);
						R.resolvePending(name);
						R.announce(name);
					});
				});
			}).catch(function (e) {
				hasError = true;
				cc.log('[res] ' + name + ': ' + e);
			});
		}));

		if (maskedPairs.length > 0) {
			p = p.then(function () {
				return Promise.all(maskedPairs.map(function (pair) {
					return R.loadMaskedTexture(pair.mask, dir + pair.colour, dir + pair.mask)
						.then(function () {
							R.resolvePending(pair.mask);
							R.announce(pair.mask);
						})
						.catch(function (e) { hasError = true; cc.log('[res] masked pair ' + pair.base + ': ' + e); });
				}));
			});
		}

		p = p.then(function () {
			return Promise.all(rest.map(function (name) {
				if (/\.sfb$/.test(name)) {
					var base = name.replace(/\.png\.sfb$/, '')
							.replace(/\.sfb$/, '');
					return fetchBuffer(dir + name).then(function (buf) {
						var tex = atlases[base]
							|| cc.textureCache.getTextureForKey(base + '.jpm');
						if (!tex) throw new Error('no atlas for ' + name);
						R.framesOf[name] = [];   /* a reload must not stack onto the old list */
						addFrames(parseSfb(buf), tex, name);
						R.frameOwner[name] = base + '.jpm';
						R.announce(name);
					}).catch(function (e) { hasError = true; cc.log('[res] ' + name + ': ' + e); });
				}
				if (/\.lan$/.test(name)) {
					return fetch(versionedUrl(dir + name)).then(function (r) { return r.text(); })
						.then(function (text) {
							/* ClientData.addLanguage splits the file on LF
							 * and then walks a quoted field until it finds
							 * the closing quote. With CRLF endings the last
							 * character of such a field is the CR, so that
							 * walk never terminates and the client hangs.
							 * The tree's extend.lan is CRLF: normalise it
							 * before handing it over. */
							text = text.split('\r').join('');
							if (R.onLanguage) R.onLanguage(text);
							R.announce(name);
						}).catch(function (e) { hasError = true; cc.log('[res] ' + name + ': ' + e); });
				}
				if (/\.(jpg|png)$/.test(name)) {
					var existingTex = cc.textureCache.getTextureForKey(name);
					if (existingTex && existingTex.isLoaded && existingTex.isLoaded()) {
						R.resolvePending(name);
						R.announce(name);
						return Promise.resolve();
					}
					return loadImage(versionedUrl(dir + name)).then(function (img) {
						/* the game addresses a container's images by
						 * entry name, not by URL; fetch directly so an unloaded
						 * emptyTexture(name) placeholder never short-circuits addImage */
						cacheUnder(name, img);
						R.resolvePending(name);
						R.announce(name);
					}).catch(function (e) {
						hasError = true;
						cc.log('[res] ' + name + ': ' + e);
					});
				}
				if (/\.bin$/.test(name)) {
					var binUrl = R.base + path.replace(/^res\//, '') + '/' + name;
					return fetch(versionedUrl(binUrl))
						.then(function (r) { return r.ok ? r.arrayBuffer() : null; })
						.then(function (buf) {
							if (buf && global.binCache) {
								var fullUrl = (R.base || 'res/') + path.replace(/^res\//, '') + '/' + name;
								global.binCache[fullUrl] = buf;
								global.binCache[fullUrl.split('?')[0]] = buf;
								global.binCache[binUrl] = buf;
								global.binCache[binUrl.split('?')[0]] = buf;
							}
						}).catch(function () {});
				}
				return Promise.resolve();
			}));
		});

		R.inflight[path] = p.then(function () {
			/* Effect containers carry their atlas index in *_tex.bin rather
			 * than a normal .sfb. Let the engine expose those regions to the
			 * shared FrameCache as soon as the container is resident. */
			if (/^res\/effects\/[^/]+\.lcres$/.test(path) &&
				global.jdzcRegisterEffectFrames) {
				global.jdzcRegisterEffectFrames(path);
			}
			if (!hasError) {
				R.loaded[path] = true;
			}
			delete R.inflight[path];
			return entries;
		});
		return R.inflight[path];
	};

	var CORE_RESIDENT_CONTAINERS = {
		'res/general.lcres': true,
		'res/avatar.lcres': true,
		'res/battle.lcres': true,
		'res/bat_loading/bat_loading.lcres': true,
		'res/props.lcres': true,
		'res/cards_back.lcres': true,
		'res/cards_back2.lcres': true,
		'res/cards_back3.lcres': true,
		'res/cards_back4.lcres': true,
		'res/effects/sd.lcres': true,
		'res/effects/vs.lcres': true,
		'res/effects/tili.lcres': true,
		'res/effects/lingjiang.lcres': true,
		'res/effects/juedou.lcres': true,
		'res/effects/huodong.lcres': true,
		'res/effects/yuanbao.lcres': true
	};
	for (var _c = 1; _c <= 10; _c++) {
		CORE_RESIDENT_CONTAINERS['res/cards_img_' + _c + '.lcres'] = true;
	}
	var LOBBY_RESIDENT_CONTAINERS = {
		'res/city.lcres': true,
		'res/city_2.lcres': true,
		'res/activity.lcres': true,
		'res/badge.lcres': true,
		'res/copy.lcres': true,
		'res/first_recharge.lcres': true,
		'res/oppo.lcres': true,
		'res/travel.lcres': true,
		'res/find.lcres': true,
		'res/effects/loading.lcres': true,
		'res/effects/loading2.lcres': true,
		'res/effects/loading3.lcres': true,
		'res/effects/haima_nv.lcres': true,
		'res/effects/youxi_nv.lcres': true
	};
	for (var _ch = 1; _ch <= 10; _ch++) {
		var _chStr = _ch < 10 ? '0' + _ch : '' + _ch;
		LOBBY_RESIDENT_CONTAINERS['res/chapter_' + _chStr + '.lcres'] = true;
	}

	R.isResident = function (path) {
		if (!path) return false;
		if (CORE_RESIDENT_CONTAINERS[path]) return true;
		if (!isIOS) {
			if (LOBBY_RESIDENT_CONTAINERS[path]) return true;
			if (path.indexOf('res/effects/') === 0 || path.indexOf('effects/') === 0) return true;
		}
		return false;
	};

	function removeAllTextureAliases(tex, primaryKey) {
		if (!window.cc || !cc.textureCache) return;
		if (tex && cc.textureCache._textures) {
			var dict = cc.textureCache._textures;
			var keysToDelete = [];
			for (var k in dict) {
				if (dict[k] === tex) {
					keysToDelete.push(k);
				}
			}
			for (var i = 0; i < keysToDelete.length; i++) {
				cc.textureCache.removeTextureForKey(keysToDelete[i]);
			}
		} else if (primaryKey && typeof cc.textureCache.removeTextureForKey === 'function') {
			cc.textureCache.removeTextureForKey(primaryKey);
		}
	}

	R.unloadContainer = function (name) {
		if (!name) return;
		var rawName = typeof name === 'string' ? name : '';
		if (!rawName) return;
		var path = (R.containerOf && R.containerOf[rawName]) ? R.containerOf[rawName] :
			(rawName.indexOf('res/') === 0 ? rawName : 'res/' + rawName);
		if (path && !/\.lcres$/i.test(path)) {
			path = path.replace(/\.(jpm|png\.sfb|sfb)$/i, '') + '.lcres';
		}
		if (R.isResident(path) || R.isResident(rawName)) {
			return;
		}
		var isMobileOrIOS = isIOS || (typeof cc !== 'undefined' && cc.sys && cc.sys.isMobile) || /Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent);
		if (!isMobileOrIOS) return;
		if (!/thumb_/i.test(path) && !LOBBY_RESIDENT_CONTAINERS[path]) {
			return;
		}
		// Never evict a container while it is still downloading/compositing
		if (R.inflight[path] || R.inflight[rawName]) {
			return;
		}
		var entries = R.entriesOf(path) || R.entriesOf(rawName);
		// Never evict a container whose texture is still actively used on screen (e.g., deck cards while paging)
		if (entries && Array.isArray(entries) && window.cc && cc.textureCache && global.jdzcIsTextureUnused) {
			for (var ei = 0; ei < entries.length; ei++) {
				var activeTex = cc.textureCache.getTextureForKey(entries[ei]);
				if (activeTex && !global.jdzcIsTextureUnused(activeTex)) {
					return;
				}
			}
		}
		delete R.loaded[path];
		delete R.loaded[rawName];
		if (entries && Array.isArray(entries)) {
			entries.forEach(function (entry) {
				if (R.pending && R.pending[entry] && R.pending[entry].length) {
					return;
				}
				delete R.containerOf[entry];
				if (/\.sfb$/.test(entry)) {
					delete R.frameOwner[entry];
					delete R.framesOf[entry];
				}
				if (window.cc && cc.textureCache) {
					var tex = cc.textureCache.getTextureForKey(entry);
					if (tex) {
						if (!/thumb_/i.test(path) && cc.spriteFrameCache && typeof cc.spriteFrameCache.removeSpriteFramesFromTexture === 'function') {
							try { cc.spriteFrameCache.removeSpriteFramesFromTexture(tex); } catch (e) {}
						}
						removeAllTextureAliases(tex, entry);
						if (typeof tex.releaseTexture === 'function' && (!global.jdzcIsTextureUnused || global.jdzcIsTextureUnused(tex))) {
							try { tex.releaseTexture(); } catch (e) {}
						}
					} else {
						cc.textureCache.removeTextureForKey(entry);
					}
				}
			});
		}
	};

	var CORE_RESIDENT_JPGS = [
		'res/jpg/world_bg.jpg',
		'res/jpg/legend_bg.jpg',
		'res/jpg/city_bg_01.jpg',
		'res/jpg/ui_scene_bg.jpg',
		'res/jpg/battle_frame_bg.jpg',
		'res/jpg/load_btn_server.jpg',
		'res/jpg/load_btn_agreement.jpg'
	];

	var EXTRA_RESIDENT_JPGS = [
		'res/jpg/skin_frame.jpg',
		'res/jpg/skin_bg.jpg',
		'res/bat_scene/bat_scene_1_bg.jpg',
		'res/bat_scene/bat_scene_11_bg.jpg',
		'res/bat_scene/bat_scene_12_bg.jpg',
		'res/bat_scene/bat_scene_13_bg.jpg',
		'res/bat_scene/bat_scene_14_bg.jpg',
		'res/bat_scene/bat_scene_15_bg.jpg',
		'res/bat_scene/bat_scene_16_bg.jpg',
		'res/bat_scene/bat_scene_17_bg.jpg',
		'res/bat_scene/bat_scene_21_bg.jpg'
	];

	var EXTRA_RESIDENT_MASKED = [
		{ key: 'res/jpg/lottery_221001.jpg', colour: 'res/jpg/lottery_221001.jpg', mask: 'res/jpg/lottery_221001_mask.png' },
		{ key: 'res/jpg/lottery_222001.jpg', colour: 'res/jpg/lottery_222001.jpg', mask: 'res/jpg/lottery_222001_mask.png' },
		{ key: 'res/jpg/lottery_223001.jpg', colour: 'res/jpg/lottery_223001.jpg', mask: 'res/jpg/lottery_223001_mask.png' },
		{ key: 'res/jpg/lottery_224001.jpg', colour: 'res/jpg/lottery_224001.jpg', mask: 'res/jpg/lottery_224001_mask.png' },
		{ key: 'res/jpg/lottery_225001.jpg', colour: 'res/jpg/lottery_225001.jpg', mask: 'res/jpg/lottery_225001_mask.png' },
		{ key: 'res/jpg/lottery_226001.jpg', colour: 'res/jpg/lottery_226001.jpg', mask: 'res/jpg/lottery_226001_mask.png' },
		{ key: 'res/jpg/lottery_227001.jpg', colour: 'res/jpg/lottery_227001.jpg', mask: 'res/jpg/lottery_227001_mask.png' },
		{ key: 'res/jpg/lottery_228001.jpg', colour: 'res/jpg/lottery_228001.jpg', mask: 'res/jpg/lottery_228001_mask.png' },
		{ key: 'res/jpg/lottery_229001.jpg', colour: 'res/jpg/lottery_229001.jpg', mask: 'res/jpg/lottery_229001_mask.png' },
		{ key: 'res/jpg/lottery_230001.jpg', colour: 'res/jpg/lottery_230001.jpg', mask: 'res/jpg/lottery_230001_mask.png' },
		{ key: 'res/jpg/lottery_231001.jpg', colour: 'res/jpg/lottery_231001.jpg', mask: 'res/jpg/lottery_231001_mask.png' },
		{ key: 'res/jpg/lottery_232001.jpg', colour: 'res/jpg/lottery_232001.jpg', mask: 'res/jpg/lottery_232001_mask.png' },
		{ key: 'res/jpg/lottery_233001.jpg', colour: 'res/jpg/lottery_233001.jpg', mask: 'res/jpg/lottery_233001_mask.png' },
		{ key: 'res/jpg/lottery_234001.jpg', colour: 'res/jpg/lottery_234001.jpg', mask: 'res/jpg/lottery_234001_mask.png' },
		{ key: 'res/jpg/lottery_235001.jpg', colour: 'res/jpg/lottery_235001.jpg', mask: 'res/jpg/lottery_235001_mask.png' },
		{ key: 'res/jpg/lottery_236001.jpg', colour: 'res/jpg/lottery_236001.jpg', mask: 'res/jpg/lottery_236001_mask.png' }
	];

	/* Preload core resident background images before entering game (same fast path across all platforms) */
	R.preloadResidentImages = function () {
		return runWorkerPool(CORE_RESIDENT_JPGS, isMobileDevice ? 4 : 7, function (path) {
			return R.loadTexture(path).catch(function () {});
		});
	};

	/* Desktop background warm-up for secondary battle/pack backgrounds after lobby loads */
	R.preloadSecondaryResidentImages = function () {
		if (isIOS || isMobileDevice) return Promise.resolve();
		return runWorkerPool(EXTRA_RESIDENT_JPGS, 4, function (path) {
			return R.loadTexture(path).catch(function () {});
		}).then(function () {
			return runWorkerPool(EXTRA_RESIDENT_MASKED, 3, function (item) {
				return R.loadMaskedTexture(item.key, item.colour, item.mask).catch(function () {});
			});
		});
	};

	/* Preload all audio assets into CacheStorage / browser cache */
	R.preloadAllAudio = function (onProgress) {
		var audios = (R.manifest && R.manifest.audios) ? R.manifest.audios : [];
		if (!audios.length) return Promise.resolve();
		var total = audios.length;
		var loaded = 0;
		var concurrency = isMobileDevice ? 4 : 6;
		return runWorkerPool(audios, concurrency, function (path) {
			var url = versionedUrl(path);
			return fetch(url).then(function () {
				loaded++;
				if (onProgress) onProgress(loaded, total, path);
			}).catch(function () {
				loaded++;
				if (onProgress) onProgress(loaded, total, path);
			});
		});
	};

	/* Preload all card thumbnails into texture memory and CacheStorage */
	R.preloadAllCardThumbnails = function (onProgress) {
		var thumbs = (R.manifest && R.manifest.thumbs) ? R.manifest.thumbs : null;
		if (!thumbs) return Promise.resolve();
		var queue = [];
		var queuedSet = {};
		function addToQueue(p) {
			if (!p) return;
			if (!queuedSet[p] && R.manifest && R.manifest.containers && R.manifest.containers[p]) {
				queuedSet[p] = true;
				queue.push(p);
			}
		}

		/* Priority 1: Priority new cards and traps/magics first so deck views are instantaneous */
		PRIORITY_CARD_IDS.forEach(function (id) {
			['thumb_trap', 'thumb_magic', 'thumb_rare', 'thumb_monster'].forEach(function (type) {
				addToQueue('res/' + type + '/' + id + '.lcres');
				addToQueue('res/' + type + '/' + id + '_3.lcres');
			});
		});

		['thumb_trap', 'thumb_magic', 'thumb_rare', 'thumb_monster'].forEach(function (type) {
			var ids = thumbs[type] || [];
			ids.forEach(function (id) {
				addToQueue('res/' + type + '/' + id + '.lcres');
				addToQueue('res/' + type + '/' + id + '_3.lcres');
			});
		});

		/* Preload battlefield cutouts (_f) so summoning in battle is zero-delay */
		if (R.manifest && R.manifest.containers) {
			for (var c in R.manifest.containers) {
				if (c.indexOf('_f.lcres') >= 0 || c.indexOf('_f/') >= 0) {
					addToQueue(c);
				}
			}
		}

		/* Ensure all custom card containers are preloaded */
		if (R.CUSTOM_ICON_REPLACEMENTS) {
			Object.keys(R.CUSTOM_ICON_REPLACEMENTS).forEach(function (k) {
				var m = /^card_ico_(\d+)(_3)?$/.exec(k);
				if (m) {
					var id = m[1];
					['thumb_trap', 'thumb_magic', 'thumb_rare', 'thumb_monster'].forEach(function (t) {
						addToQueue('res/' + t + '/' + id + '.lcres');
						addToQueue('res/' + t + '/' + id + '_3.lcres');
						addToQueue('res/' + t + '_f/' + id + '.lcres');
						addToQueue('res/' + t + '_f/' + id + '_3.lcres');
					});
				}
			});
		}
		var total = queue.length;
		if (total === 0) return Promise.resolve();
		var loaded = 0;
		var concurrency = isIOS ? 6 : 10;
		return runWorkerPool(queue, concurrency, function (path) {
			return R.loadContainer(path).catch(function () {}).then(function () {
				loaded++;
				if (onProgress) onProgress(loaded, total, path);
			});
		});
	};

	/* Background preloader for desktop while player is in the lobby (skipped on mobile/iOS to prevent memory pressure) */
	R.startBackgroundPreloader = function () {
		if (isIOS || isMobileDevice) {
			console.log('[res] Background preloader skipped on mobile/iOS to prevent Jetsam memory crash');
			return;
		}
		if (R._bgPreloaderStarted) return;
		R._bgPreloaderStarted = true;
		var thumbs = (R.manifest && R.manifest.thumbs) ? R.manifest.thumbs : null;
		var queue = [];
		var queuedSet = {};
		function addContainer(p) {
			if (!p || queuedSet[p]) return;
			if (R.manifest && R.manifest.containers && R.manifest.containers[p]) {
				queuedSet[p] = true;
				queue.push(p);
			}
		}
		PRIORITY_CARD_IDS.forEach(function (id) {
			['thumb_trap', 'thumb_magic', 'thumb_rare', 'thumb_monster'].forEach(function (type) {
				addContainer('res/' + type + '/' + id + '.lcres');
				addContainer('res/' + type + '/' + id + '_3.lcres');
			});
		});
		if (thumbs) {
			['thumb_monster', 'thumb_magic', 'thumb_trap', 'thumb_rare'].forEach(function (type) {
				var ids = thumbs[type] || [];
				ids.forEach(function (id) {
					addContainer('res/' + type + '/' + id + '.lcres');
				});
			});
		}
		var idx = 0;
		function loadBatch() {
			if (idx >= queue.length) return;
			var batch = queue.slice(idx, idx + 4);
			idx += 4;
			Promise.all(batch.map(function (path) {
				return R.loadContainer(path).catch(function () {});
			})).then(function () {
				if ('requestIdleCallback' in window) {
					window.requestIdleCallback(loadBatch, { timeout: 2000 });
				} else {
					setTimeout(loadBatch, 150);
				}
			});
		}
		setTimeout(function () {
			if (global.jdzcPreloadBattleEffects) {
				try { global.jdzcPreloadBattleEffects(); } catch (e) {}
			}
			Promise.resolve()
				.then(function () { return R.preloadSecondaryResidentImages ? R.preloadSecondaryResidentImages() : null; })
				.then(function () { return R.preloadRemainingCustomIcons ? R.preloadRemainingCustomIcons() : null; })
				.then(function () { return R.preloadAllAudio ? R.preloadAllAudio() : null; })
				.catch(function () {})
				.then(loadBatch);
		}, 3000);
	};

	/* Bitmap fonts. cc.LabelBMFont wants the .fnt already parsed in
	 * cc.loader's cache and fails outright if it is not, and the game builds
	 * labels the moment a screen appears. There are seven of them; load them
	 * all before Lua starts, under the same paths the game names. */
	R.preloadFonts = function () {
		var fonts = R.manifest.files
			.filter(function (f) { return /\.fnt$/i.test(f); })
			.map(function (f) { return R.base + f.replace(/^res\//, ''); });

		var timeout = new Promise(function (resolve) { setTimeout(resolve, 3000); });

		var loadBMFonts = new Promise(function (resolve) {
			cc.loader.load(fonts, function () { resolve(fonts.length); });
		});

		var loadTTFFonts = (typeof document !== 'undefined' && document.fonts && document.fonts.load)
			? Promise.all([
				document.fonts.load('16px YuGiOhFont'),
				document.fonts.load('bold 16px YuGiOhFont'),
				document.fonts.load('16px "UTM Cafeta"'),
				document.fonts.load('bold 16px "UTM Cafeta"'),
				document.fonts.load('16px "Be Vietnam Pro"'),
				document.fonts.load('bold 16px "Be Vietnam Pro"'),
				document.fonts.ready
			]).catch(function (e) {
				console.warn('[Font] Preload TTF notice:', e);
			})
			: Promise.resolve();

		return Promise.all([Promise.race([loadBMFonts, timeout]), Promise.race([loadTTFFonts, timeout])]);
	};

	/* ------------------------------------------------------------------ *
	 * .pvr.ccz -- the updater's atlas
	 *
	 * RegionScene, the first screen, gets its art from res/updater: a
	 * TexturePacker plist over a .pvr.ccz. cocos2d-html5 knows neither
	 * format. The file turns out to be the easy case -- a zlib'd PVR v2
	 * holding plain RGBA8888 -- so it is decoded here and cached under the
	 * exact path the game asks for, before Lua starts, which also keeps
	 * cc.textureCache:addImage synchronous the way the game expects.
	 * ------------------------------------------------------------------ */

	/* inflate() via browser DecompressionStream, available in every modern
	 * browser since Chrome 80 / Safari 16.4 / Firefox 113 */
	function inflate(raw) {
		var stream = new Response(raw).body
			.pipeThrough(new DecompressionStream('deflate'));
		return new Response(stream).arrayBuffer();
	}

	function pvrToCanvas(raw) {
		var v = new DataView(raw);
		var headerLen = v.getUint32(0, true);
		var height = v.getUint32(4, true), width = v.getUint32(8, true);
		var bpp = v.getUint32(24, true);
		var tag = new Uint8Array(raw, 44, 4);

		if (String.fromCharCode.apply(null, tag) !== 'PVR!')
			throw new Error('not a PVR v2 container');
		if (bpp !== 32)
			throw new Error('unsupported PVR depth ' + bpp);

		var canvas = document.createElement('canvas');
		canvas.__jdzcOwned = true;
		canvas.width = width;
		canvas.height = height;

		var image = new ImageData(
			new Uint8ClampedArray(raw, headerLen, width * height * 4),
			width, height);
		canvas.getContext('2d').putImageData(image, 0, 0);
		return canvas;
	}

	R.preloadPvr = function () {
		var wanted = R.manifest.files.filter(function (f) {
			return /\.pvr\.ccz$/i.test(f);
		});

		var pvrTimeout = new Promise(function (resolve) { setTimeout(resolve, 4000); });
		var pvrPromise = Promise.all(wanted.map(function (path) {
			return fetchBuffer(R.base + path.replace(/^res\//, ''))
				.then(function (ccz) { return inflate(ccz.slice(16)); })
				.then(function (raw) {
					cacheUnder(path, pvrToCanvas(raw));
				})
				.catch(function (e) { cc.log('[res] ' + path + ': ' + e); });
		})).then(function () { return wanted.length; });

		return Promise.race([pvrPromise, pvrTimeout]);
	};

	/* ------------------------------------------------------------------ *
	 * data dumps and loose files
	 * ------------------------------------------------------------------ */

	R.setDumps = function (dumps) { R.dumps = dumps; };

	R.dump = function (name) {
		return (R.dumps && R.dumps[name]) || null;
	};

	R.exists = function (path) {
		if (!path) return false;
		if (typeof path === 'string') {
			path = path.split('?')[0];
			if (path.indexOf('res/new/') === 0 || path.indexOf('new/') === 0) return true;
		}
		if (CUSTOM_ICON_REPLACEMENTS && CUSTOM_ICON_REPLACEMENTS[path]) return true;
		if (!R.manifest) return false;
		if (!R.filesSet && R.manifest.files) {
			R.filesSet = new Set(R.manifest.files);
		}
		if (R.filesSet) {
			if (R.filesSet.has(path)) return true;
			var jpgPath = path.replace(/\.jpm$/, '.jpg');
			if (jpgPath !== path && R.filesSet.has(jpgPath)) return true;
		} else if (R.manifest.files) {
			if (R.manifest.files.indexOf(path) >= 0) return true;
			var jpgPath = path.replace(/\.jpm$/, '.jpg');
			if (jpgPath !== path && R.manifest.files.indexOf(jpgPath) >= 0) return true;
		}
		if (R.containerOf && R.containerOf[path]) return true;
		if (!R.containerEntriesSet && R.manifest.containers) {
			var set = new Set();
			for (var c in R.manifest.containers) {
				var ents = R.manifest.containers[c];
				if (ents) {
					for (var i = 0; i < ents.length; i++) set.add(ents[i]);
				}
			}
			R.containerEntriesSet = set;
		}
		if (R.containerEntriesSet && R.containerEntriesSet.has(path)) return true;
		return !!R.entriesOf(path);
	};

	R.textOf = function (path) {
		return R.texts ? (R.texts[path] || null) : null;
	};

	/* [width, height] of a loose image, known before it downloads */
	R.sizeOf = function (path) {
		if (!path) return null;
		if (typeof path === 'string') path = path.split('?')[0];
		if (R.manifest && R.manifest.sizes) {
			var norm = path.replace(/\.jpm$/, '.jpg');
			var found = R.manifest.sizes[path] || R.manifest.sizes[norm] ||
			            R.manifest.sizes[path.replace(/^res\//, '')] ||
			            R.manifest.sizes[norm.replace(/^res\//, '')] ||
			            R.manifest.sizes['res/' + path.replace(/^res\//, '')] ||
			            R.manifest.sizes['res/' + norm.replace(/^res\//, '')];
			if (found && Array.isArray(found) && typeof found[0] === 'number') return found;
		}
		if (path === 'res/new/bg.png' || path === 'new/bg.png') {
			return [1024, 1024];
		}
		if (path === 'res/new/khung.png' || path === 'new/khung.png' || path === 'res/new/ui/khung.png' || path === 'new/ui/khung.png') {
			return [797, 797];
		}
		var mBtn = path.match(/(?:res\/)?new\/buttons\/[a-z]+_(\d+)x(\d+)\.png/);
		if (mBtn) {
			return [parseInt(mBtn[1], 10), parseInt(mBtn[2], 10)];
		}
		if (/^\d+(_\d+)?\.(jpm|jpg)$/.test(path) || /thumb_(monster|magic|trap|rare)\/\d+(_\d+)?\.(jpm|jpg)$/.test(path)) {
			return [256, 256];
		}
		if (/lottery_\d+\.(jpg|png)$/.test(path)) {
			return [252, 530];
		}
		return null;
	};

	/* Small text resources the game reads synchronously (plists, bitmap font
	 * descriptors). There is no synchronous file IO in a browser, so they are
	 * fetched once at boot and answered from memory afterwards. */
	R.preloadTexts = function () {
		var wanted = R.manifest.files.filter(function (f) {
			return /\.(plist|fnt|csv|txt)$/i.test(f);
		});

		R.texts = {};
		return Promise.all(wanted.map(function (path) {
			return fetch(versionedUrl(R.base + path.replace(/^res\//, '')))
				.then(function (r) { return r.ok ? r.text() : null; })
				.then(function (text) {
					/* the plists ship with a BOM, which the XML parser
					 * refuses */
					if (text) R.texts[path] = text.replace(/^\uFEFF/, '');
				})
				.catch(function () { /* optional */ });
		})).then(function () { return wanted.length; });
	};

	/* The language table.
	 *
	 * main.lua calls lc.App:loadRes("res/lan.lcres") as its very first act and
	 * then builds RegionScene, which reads Str(STR.VERSION) while doing it. On
	 * the device that load is synchronous -- the table is complete before the
	 * next line runs. Here it is a 4 MB fetch, so the first screen used to be
	 * built against an empty table: Str() returned nil, the version label threw
	 * "attempt to concatenate a nil value" out of RegionScene.init, and the
	 * scene came up with no children at all -- a black screen.
	 *
	 * So fetch it before Lua starts and hand it over the moment Lua registers
	 * its parser, which reproduces the device's ordering. */
	R.preloadLanguage = function () {
		var entries = (R.manifest.containers['res/lan.lcres'] || [])
			.filter(function (e) { return /\.lan$/i.test(e); });

		R.languageTexts = [];
		return Promise.all(entries.map(function (name) {
			return fetch(versionedUrl(R.base + 'lan.lcres/' + name))
				.then(function (r) { return r.ok ? r.text() : null; })
				.then(function (text) {
					if (!text) return;
					/* addLanguage splits on LF and then walks a quoted field
					 * to its closing quote; with CRLF the last character of
					 * such a field is the CR and the walk never ends. */
					R.languageTexts.push(text.split('\r').join(''));
				})
				.catch(function () { /* optional */ });
		})).then(function () { return entries.length; });
	};

	function loadCustomTexturePath(path) {
		return new Promise(function (resolve) {
			if (!path || typeof path !== 'string') return resolve(null);
			var timer = setTimeout(function () { resolve(null); }, 15000);
			var vPath = versionedUrl(path);
			cc.textureCache.addImage(vPath, function (tex) {
				clearTimeout(timer);
				if (tex && !(tex instanceof Error)) {
					cc.textureCache._textures[path] = tex;
					cc.textureCache._textures[vPath] = tex;
					cc.textureCache._textures[path.replace(/^res\//, '')] = tex;
					cc.textureCache._textures[path.split('/').pop()] = tex;
				}
				resolve(tex);
			});
		});
	}

	function registerCustomIconFrame(name) {
		var info = CUSTOM_ICON_REPLACEMENTS[name];
		if (!info) return;
		var p = (typeof info === 'string') ? info : info.path;
		if (!p || typeof p !== 'string') return;
		var w = info.w || 82;
		var h = info.h || 82;
		var tex = cc.textureCache.getTextureForKey(p) || cc.textureCache.getTextureForKey(versionedUrl(p));
		if (tex && !(tex instanceof Error)) {
			var frame = new cc.SpriteFrame(tex, cc.rect(0, 0, w, h), false, cc.p(0, 0), cc.size(w, h));
			frame._textureLoaded = (typeof tex.isLoaded === 'function') ? tex.isLoaded() : true;
			cc.spriteFrameCache.addSpriteFrame(frame, name);
			R.resolveFrame(name, frame);
		}
	}

	/* Preload core UI icons/buttons during boot; card_ico_* load lazily on demand (and trickle in desktop background) */
	R.preloadCustomAssets = function () {
		var assets = [
			'res/new/bg.png',
			'res/new/khung.png',
			'res/jpg/city_bg_01.jpg',
			'res/updater/loading.jpg',
			'res/new/shop.png',
			'res/new/pvp.png',
			'res/new/deck.png',
			'res/new/fashion.png',
			'res/new/boxmagic.png',
			'res/new/guild.png',
			'res/new/linh_thach_34.png',
			'res/new/linh_thach_76.png',
			'res/new/linh_thach_vip_36.png',
			'res/new/linh_thach_vip_76.png',
			'res/new/card_back_0.png',
			'res/new/card_back_square_0.png',
			'res/new/buttons/confirm_120x60.png',
			'res/new/buttons/confirm_140x78.png',
			'res/new/buttons/confirm_160x78.png',
			'res/new/buttons/confirm_180x78.png',
			'res/new/buttons/confirm_200x78.png',
			'res/new/buttons/confirm_220x78.png',
			'res/new/buttons/confirm_240x78.png',
			'res/new/buttons/cancel_120x60.png',
			'res/new/buttons/cancel_140x78.png',
			'res/new/buttons/cancel_160x78.png',
			'res/new/buttons/cancel_180x78.png',
			'res/new/buttons/cancel_200x78.png',
			'res/new/buttons/cancel_220x78.png',
			'res/new/buttons/cancel_240x78.png',
			'res/new/buttons/red_120x60.png',
			'res/new/buttons/red_140x78.png',
			'res/new/buttons/red_160x78.png',
			'res/new/buttons/red_180x78.png',
			'res/new/buttons/red_200x78.png',
			'res/new/buttons/red_220x78.png',
			'res/new/buttons/red_240x78.png'
		];
		var coreNames = [];
		Object.keys(CUSTOM_ICON_REPLACEMENTS).forEach(function (k) {
			if (/^card_ico_/i.test(k)) return;
			coreNames.push(k);
			var entry = CUSTOM_ICON_REPLACEMENTS[k];
			var p = (typeof entry === 'string') ? entry : (entry && entry.path);
			if (p && typeof p === 'string' && assets.indexOf(p) < 0) assets.push(p);
		});
		return runWorkerPool(assets, isMobileDevice ? 4 : 10, loadCustomTexturePath).then(function () {
			coreNames.forEach(registerCustomIconFrame);
		}).catch(function(e) { console.warn('[res] preloadCustomAssets notice:', e); });
	};

	/* Desktop background warm-up for card_ico_* after lobby opens */
	R.preloadRemainingCustomIcons = function () {
		if (isIOS || isMobileDevice) return Promise.resolve();
		var icoNames = [];
		var iconPaths = [];
		Object.keys(CUSTOM_ICON_REPLACEMENTS).forEach(function (k) {
			if (!/^card_ico_/i.test(k)) return;
			icoNames.push(k);
			var entry = CUSTOM_ICON_REPLACEMENTS[k];
			var p = (typeof entry === 'string') ? entry : (entry && entry.path);
			if (p && typeof p === 'string' && iconPaths.indexOf(p) < 0) iconPaths.push(p);
		});
		return runWorkerPool(iconPaths, 4, loadCustomTexturePath).then(function () {
			icoNames.forEach(registerCustomIconFrame);
		}).catch(function () {});
	};

	R.announce = function (name) {
		if (R.onEntry) R.onEntry(name);
	};

	/* ------------------------------------------------------------------ *
	 * sprites waiting for their art
	 *
	 * Each card thumbnail is its own container, and the game asks for the
	 * texture in the same breath as it asks for the load -- on the device
	 * that was one synchronous call. Here the sprite comes back empty and is
	 * filled in when its container lands, a moment later.
	 * ------------------------------------------------------------------ */

	R.pending = {};

	R.awaitTexture = function (key, sprite) {
		(R.pending[key] || (R.pending[key] = [])).push(sprite);
	};

	R.resolvePending = function (key) {
		var waiting = R.pending[key];
		if (!waiting) return;
		delete R.pending[key];

		var texture = cc.textureCache.getTextureForKey(key);
		if (!texture) return;

		for (var i = 0; i < waiting.length; i++) {
			global.jdzcAttachTexture(waiting[i], texture);
		}
	};

	/* called once from Lua: R.onEntry dispatches Data.Event.resource */
	R.setCallbacks = function (onEntry, onLanguage) {
		R.onEntry = onEntry;
		R.onLanguage = onLanguage;

		/* The language table was fetched before Lua existed. Give it to the
		 * parser now, in the order the device would have read it. */
		(R.languageTexts || []).forEach(function (text) { onLanguage(text); });
	};

	/* Lua asks for a container. The bytes arrive later, through onEntry,
	 * but the entry list itself is known from the manifest and some
	 * callers (main.lua's data.lcres pass) use it right away. */
	R.load = function (path) {
		var entries = R.entriesOf(path) || [];

		/* The device read a container off disk and had every texture in
		 * hand on the next line. Here the bytes are still on their way, so
		 * register an empty one per image now and let loadContainer fill
		 * it: ClientView.getCardImageName asks the cache for a card's art
		 * the moment it asks for the container, and falls back to card
		 * 10001's picture for anything the cache does not know -- which
		 * left every card in the game showing the same dragon. */
		entries.forEach(function (name) {
			if (/\.(jpg|png|jpm)$/.test(name) &&
			    !cc.textureCache.getTextureForKey(name)) {
				cc.textureCache._textures[name] = emptyTexture(name);
			}
		});

		R.loadContainer(path);
		return entries;
	};

	global.jdzcRes = R;
})(window);
