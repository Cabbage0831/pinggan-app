"""Makes the QR code friends scan to download Pinggan.

It points at the newest GitHub release's APK, a link that never changes,
so the same QR code works for every update. Needs `pip install segno`.

    python tool/make_qr.py [output folder]

Writes pinggan-download-qr.png (for sharing and printing) and
pinggan-download-qr.svg (sharp at any size) to the folder, by default
../releases next to the app folder.
"""
import pathlib
import sys

import segno

URL = (
    'https://github.com/Cabbage0831/pinggan-releases'
    '/releases/latest/download/pinggan.apk'
)
TEAL = '#0E7466'  # Pinggan's brand colour (AppColors.primary)


def main() -> None:
    here = pathlib.Path(__file__).resolve().parent
    out = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else (
        here.parent.parent / 'releases'
    )
    out.mkdir(parents=True, exist_ok=True)
    # Level Q (25% recovery): still scans if a corner is creased or smudged.
    qr = segno.make(URL, error='q', micro=False)
    png = out / 'pinggan-download-qr.png'
    svg = out / 'pinggan-download-qr.svg'
    # Dark teal on white keeps the contrast phone cameras need; a 4-module
    # quiet zone is the standard margin.
    qr.save(png, scale=16, border=4, dark=TEAL, light='white')
    qr.save(svg, scale=16, border=4, dark=TEAL, light='white')
    print(f'QR version {qr.version}, error level {qr.error}')
    print(f'{png}\n{svg}\n-> {URL}')


if __name__ == '__main__':
    main()
