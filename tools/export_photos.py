"""Export the photos used on the Resources pages.

Reads the original photos from resource_content/ (local only: git-ignored and excluded from
the Jekyll build) and writes web copies to assets/images/resources/:
- NAME.jpg, at most 1600 px on the long side (the panorama banner: 2400 px)
- NAME-small.jpg, at most 720 px, shown in the cards
A photo can be cropped first: give the box as fractions of the width and height
(left, top, right, bottom). A full size given as (width, height) is exact: the photo is
cropped from its centre to that shape, as for the link-preview image (1200 x 630).

All metadata, including GPS location and camera details, is dropped. When the camera that
took a photo is listed in CAMERAS, the photographer and the year the photo was taken are
written into the copy's Artist and Copyright fields, and printed so that the same credit can
be given as `credit` in the page's front matter. If the photo records no date, the credit is
the photographer's name alone. A photo from any other camera is exported without a credit.
When you know who took a photo that the camera data cannot credit, give it in CREDITS.

Usage, from the repository root (needs Pillow):
    python tools/export_photos.py            # every photo
    python tools/export_photos.py NAME ...   # only these output names
"""
import sys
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

# Source photo (relative to resource_content/) -> (output name, full-size edge, thumbnail edge or None[, crop box]).
# A source can be listed more than once with " #" and a note after its path, for a second copy.
PHOTOS = {
    "brusdalsvatnet/PXL_20240907_172618793.PANO.jpg": ("brusdalsvatnet-panorama", 2400, None),
    # The og:image of every page, in _layouts/default.html.
    "brusdalsvatnet/PXL_20240907_172618793.PANO.jpg #preview": ("brusdalsvatnet-preview", (1200, 630), None, (0.42, 0.0, 0.90, 1.0)),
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
    "OceanAlpha/OceanAlpha_SamplingDay1.JPG": ("oceanalpha-base-station", 1600, 720, (0.12, 0.2, 0.92, 1.0)),
    "lab/Joseph_MembraneFiltrationBench.JPG": ("lab-membrane-filtration", 1600, 720),
    "lab/OceanAlpha_inside_compartment.JPG": ("lab-sampler-compartment", 1600, 720),
    "lab/RoadSnowSamples_thawing_at_VannLab.JPG": ("lab-snow-samples", 1600, 720),
    "lab/YSI_QuatroPro_multiparameter.jpg": ("lab-proquatro-meter", 1600, 720),
}

# Credits that the camera data cannot give (no date, or a camera not in CAMERAS): output name -> (photographer, year).
CREDITS = {
    "oceanalpha-base-station": ("Joseph Kwarko-Kyei", "2024"),
    "lab-proquatro-meter": ("Joseph Kwarko-Kyei", "2024"),
}

ARTIST, COPYRIGHT, MODEL, DATETIME, EXIF_IFD, DATETIME_ORIGINAL = 0x013B, 0x8298, 0x0110, 0x0132, 0x8769, 0x9003


def credit_for(image):
    """Return (photographer, year or None) from the camera metadata, or None when the photographer is unclear."""
    exif = image.getexif()
    model = str(exif.get(MODEL) or "")
    taken = str(exif.get_ifd(EXIF_IFD).get(DATETIME_ORIGINAL) or exif.get(DATETIME) or "")
    year = taken[:4]
    photographer = next((name for camera, name in CAMERAS.items() if camera in model), None)
    if not photographer:
        return None
    return photographer, (year if year.isdigit() else None)


def save(image, edge, path, credit):
    if isinstance(edge, tuple):
        copy = ImageOps.fit(image, edge, Image.LANCZOS)
    else:
        copy = image.copy()
        copy.thumbnail((edge, edge), Image.LANCZOS)
    options = {"quality": 80, "optimize": True, "progressive": True}
    if credit:
        exif = Image.Exif()
        exif[ARTIST] = credit[0]
        exif[COPYRIGHT] = f"(c) {credit[1]} {credit[0]}" if credit[1] else f"(c) {credit[0]}"
        options["exif"] = exif
    copy.save(path, "JPEG", **options)


def main():
    TARGET.mkdir(parents=True, exist_ok=True)
    wanted = set(sys.argv[1:])
    unknown = wanted - {entry[0] for entry in PHOTOS.values()}
    if unknown:
        sys.exit(f"No photo named {', '.join(sorted(unknown))}")
    for source, (name, full, small, *crop) in PHOTOS.items():
        if wanted and name not in wanted:
            continue
        original = Image.open(SOURCE / source.split(" #")[0])
        credit = CREDITS.get(name) or credit_for(original)
        image = ImageOps.exif_transpose(original).convert("RGB")
        if crop:
            left, top, right, bottom = crop[0]
            width, height = image.size
            image = image.crop((round(left * width), round(top * height), round(right * width), round(bottom * height)))
        save(image, full, TARGET / f"{name}.jpg", credit)
        if small:
            save(image, small, TARGET / f"{name}-small.jpg", credit)
        if credit:
            print(f'{name}: credit: "{credit[0]}' + (f', {credit[1]}"' if credit[1] else '" (no date in the photo)'))
        else:
            print(f"{name}: no credit (camera not in CAMERAS)")


if __name__ == "__main__":
    main()
