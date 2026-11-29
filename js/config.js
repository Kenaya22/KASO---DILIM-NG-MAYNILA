/* Kaso: Dilim ng Maynila — version and download links.
   The release workflow (.github/workflows/release.yml) uploads these files to GitHub Releases.
   "releases/latest/download/<file>" always points to the newest release. Leave a link '' to hide it. */
var GAME_VERSION = '1.0.0';
var DL_BASE = 'https://github.com/Kenaya22/KASO---DILIM-NG-MAYNILA/releases/latest/download/';
var DOWNLOADS = {
  apk: DL_BASE + 'kaso-dilim-ng-maynila.apk',
  win: DL_BASE + 'kaso-dilim-ng-maynila-setup.exe',
  winPortable: DL_BASE + 'kaso-dilim-ng-maynila-portable.exe',
  mac: DL_BASE + 'kaso-dilim-ng-maynila.dmg',
  linux: DL_BASE + 'kaso-dilim-ng-maynila.AppImage',
  html: DL_BASE + 'kaso-dilim-ng-maynila.html',
  zip: DL_BASE + 'kaso-dilim-ng-maynila-web.zip',
  page: 'https://kenaya22.github.io/KASO---DILIM-NG-MAYNILA/download.html',
  releases: 'https://github.com/Kenaya22/KASO---DILIM-NG-MAYNILA/releases/latest',
  itch: '',
};
