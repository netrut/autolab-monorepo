'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"flutter_bootstrap.js": "4dd68ffe6d83d988a4bf8b8bf7265231",
"version.json": "fc5919e3e477eed893065999c0f7960a",
"index.html": "dc16a2307fb9f1007c097446d6ec9540",
"/": "dc16a2307fb9f1007c097446d6ec9540",
"main.dart.js": "a1153b5145f09f5bffb570ab0edead97",
"flutter.js": "83d881c1dbb6d6bcd6b42e274605b69c",
"favicon.png": "c37ce55e5de9e12707f7cc053f5c9e5c",
"icons/Icon-192.png": "4e235d14116a33169a86d686d480c3a0",
"icons/Icon-maskable-192.png": "4e235d14116a33169a86d686d480c3a0",
"icons/Icon-maskable-512.png": "76e23270f888923a8d327520989338e5",
"icons/Icon-512.png": "76e23270f888923a8d327520989338e5",
"manifest.json": "29206b97790f04e68676bf02ad6f5751",
"assets/AssetManifest.json": "d049fc093f1c60fa99c9c08d83b7f0b5",
"assets/NOTICES": "b8e3497a66e82f7ce5a5275a3d460302",
"assets/FontManifest.json": "f3505a8a31c84ac98beee19945b6ad6c",
"assets/AssetManifest.bin.json": "6e1e0b3cdeec6c0a4801899befb10d30",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "33b7d9392238c04c131b6ce224e13711",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/AssetManifest.bin": "1a56c418856b90e4b5a49f8d316f8274",
"assets/fonts/MaterialIcons-Regular.otf": "b9108d3372fb8834e2786fa18da6ec3c",
"assets/assets/jsons/Animation_-_1747813541081.json": "e86414adbc07684ea5947093620b96c7",
"assets/assets/images/AutoLab_splash_screen_service.png": "828c83cc797793e8b34cd6ad1fe8421f",
"assets/assets/images/AutoLabLogo.png": "2e499a810d715571212fd35de1013510",
"assets/assets/images/car11.png": "af3e2877c1d884e15b2c8ded2eec8535",
"assets/assets/images/bike.png": "d974ad204e325bdd61cb7537ff5c3f6d",
"assets/assets/images/two-wheeler.png": "6da390b614dcc90f9ac937011ecdcd8f",
"assets/assets/images/carContact.png": "a74b598b815e2d7c0e112dc3b219859a",
"assets/assets/images/four-wheeler.png": "062c2ff00396b123eb5cb9d1e8953613",
"assets/assets/images/AutoLabLogoAnimation.gif": "bf34043e8d61b2bafe7a3826cf6128b0",
"assets/assets/images/app_launcher_icon.png": "3976eb95eaef062c56382bae12285465",
"assets/assets/images/contact-us.png": "d7a6ae5b2a78176d60ad9509981995f8",
"assets/assets/images/due-services.png": "b4b07d1c60ad9425b251a5fe569b4457",
"assets/assets/images/home2_1.png": "f107970df1cbf9a952fd339c78e71461",
"assets/assets/images/carApp1.png": "e5dcd92612717d8d94ab742281fa0513",
"assets/assets/images/home_3.png": "9d2546fef738bf8b8824d32703c66c5f",
"assets/assets/images/next_service.png": "f93ca158e447bf04a9abb2979107a901",
"assets/assets/images/due_service.png": "1144e8bcbd14555313052046b2342677",
"assets/assets/images/favicon.png": "5dcef449791fa27946b3d35ad8803796",
"assets/assets/images/carApp2.png": "531e7255f66a9e44bafe72d3dcf18c1d",
"assets/assets/images/app_icon_foreground.png": "4b6c84b8b907e5ebafc15d1059d76134",
"assets/assets/images/home_4.png": "62f3da8c698c87748232ef4c5ed35539",
"assets/assets/images/app_icon_plain.png": "31a92a42f36b01e32334e95b3acbdc1a",
"assets/assets/images/next-services.png": "821e5d41ebfdc1193a41082b50c3de5c",
"assets/assets/images/home2.png": "ee03eec1176340e2df981b35547030be",
"assets/assets/images/header-car.png": "9e5d2b5f27967671cbc29c689683d71d",
"assets/assets/images/service_update_img.png": "75a75d7046a3c71dc2835b99988df140",
"assets/assets/images/home1.png": "f48f14e10c3a2e86c89c9e30086b7b21",
"assets/assets/images/carApp.png": "5291740c43eb63146ec0c7c906ce3deb",
"assets/assets/fonts/InterTight-SemiBold.ttf": "27b96747076190229e7a9598601b6c83",
"assets/assets/fonts/InterTight-Bold.ttf": "d47ba303a1e845d1fe4d7872dfa91677",
"assets/assets/fonts/Poppins-BoldItalic.ttf": "7e1e004f5521316bff7813cb60f83727",
"assets/assets/fonts/Poppins-Medium.ttf": "614a91afc751f09d049231f828801c20",
"assets/assets/fonts/InterTight-Medium.ttf": "f099d2933b2bd7850e3eca4824efa6c8",
"assets/assets/fonts/InterTight-Regular.ttf": "a199e0eb3432e76439e92218dba674d2",
"assets/assets/fonts/Poppins-Regular.ttf": "07502c4fe46025097dd8b1e331182ee0",
"assets/assets/fonts/Poppins-Bold.ttf": "124cd57d8f41f6db22a724f882dca3f4",
"assets/assets/fonts/Poppins-SemiBold.ttf": "0fc985df77c6b59d37e79b97ed7fb744",
"assets/assets/fonts/Poppins-Italic.ttf": "cd6b896a19b4babd1a2fa07498e9fc47",
"canvaskit/skwasm.js": "ea559890a088fe28b4ddf70e17e60052",
"canvaskit/skwasm.js.symbols": "e72c79950c8a8483d826a7f0560573a1",
"canvaskit/canvaskit.js.symbols": "bdcd3835edf8586b6d6edfce8749fb77",
"canvaskit/skwasm.wasm": "39dd80367a4e71582d234948adc521c0",
"canvaskit/chromium/canvaskit.js.symbols": "b61b5f4673c9698029fa0a746a9ad581",
"canvaskit/chromium/canvaskit.js": "8191e843020c832c9cf8852a4b909d4c",
"canvaskit/chromium/canvaskit.wasm": "f504de372e31c8031018a9ec0a9ef5f0",
"canvaskit/canvaskit.js": "728b2d477d9b8c14593d4f9b82b484f3",
"canvaskit/canvaskit.wasm": "7a3f4ae7d65fc1de6a6e7ddd3224bc93"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
