"""Export the photos used on the Resources pages.

Reads the original photos from resource_content/ (local only: git-ignored and excluded from
the Jekyll build) and writes web copies to assets/images/resources/:
- NAME.jpg, at most 1600 px on the long side (the panorama banner: 2400 px)
- NAME-small.jpg, at most 720 px, shown in the cards

All metadata, including GPS location and camera details, is dropped. When the camera that
took a photo is listed in CAMERAS, the photographer and the year the photo was taken are
written into the copy's Artist and Copyright fields, and printed so that the same credit can
be given as `credit` in the page's front matter. A photo from any other camera is exported
without a credit; add one by hand if you know who took it.

Usage, from the repository root (needs Pillow):
    python tools/export_photos.py
"""
from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "resource_content"
TARGET = ROOT / "assets" / "images" / "resources"

# Camera model, as recorded in the photo's metadata -> photographer.
CAMERAS = {
    "Pixel 6": "Russell Primeau",
    "Canon EOS M50": "Joseph Kwarko-Kyei",
}

# Source photo (relative to resource_content/) -> (output name, full-size edge, thumbnail edge or None).
PHOTOS = {
    "brusdalsvatnet/PXL_20240907_172618793.PANO.jpg": ("brusdalsvatnet-panorama", 2400, None),
    "profiler/Profiler_station.JPG": ("profiler-buoy", 1600, 720),
    "profiler/Profiler_YSI_EXO2.JPG": ("profiler-exo2-sonde", 1600, 720),
    "profiler/PXL_20250530_124719569.jpg": ("profiler-buoy-moored", 1600, 720),
    "met/weather_station_BrusdalNorth.JPG": ("weather-station-brusdal-north", 1600, 720),
    "mr_otter/otter_usv.JPG": ("otter-on-lake", 1600, 720),
    "mr_otter/Russell.JPG": ("otter-launch", 1600, 720),
    "mr_otter/PXL_20240321_073310293.jpg": ("otter-in-lab", 1600, 720),
    "mr_otter/PXL_20230920_101644681.jpg": ("otter-aml-sonde", 1600, 720),
    "OceanAlpha/PXL_20240321_101925185.MP.jpg": ("oceanalpha-sampler", 1600, 720),
    "OceanAlpha/Themba_OceanAlpha_manual_control.JPG": ("oceanalpha-remote-control", 1600, 720),
    "OceanAlpha/OceanAlphaSetup+Trailer.JPG": ("oceanalpha-base-station", 1600, 720),
}

ARTIST, COPYRIGHT, MODEL, DATETIME, EXIF_IFD, DATETIME_ORIGINAL = 0x013B, 0x8298, 0x0110, 0x0132, 0x8769, 0x9003


def credit_for(image):
    """Return (photographer, year) from the camera metadata, or None when it is unclear."""
    exif = image.getexif()
    model = str(exif.get(MODEL) or "")
    taken = str(exif.get_ifd(EXIF_IFD).get(DATETIME_ORIGINAL) or exif.get(DATETIME) or "")
    year = taken[:4]
    photographer = next((name for camera, name in CAMERAS.items() if camera in model), None)
    if photographer and year.isdigit():
        return photographer, year
    return None


def save(image, edge, path, credit):
    copy = image.copy()
    copy.thumbnail((edge, edge), Image.LANCZOS)
    options = {"quality": 80, "optimize": True, "progressive": True}
    if credit:
        exif = Image.Exif()
        exif[ARTIST] = credit[0]
        exif[COPYRIGHT] = f"(c) {credit[1]} {credit[0]}"
        options["exif"] = exif
    copy.save(path, "JPEG", **options)


def main():
    TARGET.mkdir(parents=True, exist_ok=True)
    for source, (name, full, small) in PHOTOS.items():
        original = Image.open(SOURCE / source)
        credit = credit_for(original)
        image = ImageOps.exif_transpose(original).convert("RGB")
        save(image, full, TARGET / f"{name}.jpg", credit)
        if small:
            save(image, small, TARGET / f"{name}-small.jpg", credit)
        print(f"{name}: " + (f'credit: "{credit[0]}, {credit[1]}"' if credit else "no credit (camera not in CAMERAS)"))


if __name__ == "__main__":
    main()
