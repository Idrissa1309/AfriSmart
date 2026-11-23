"""Crop UI assets from the Maquette mockups for the Flutter app."""
from pathlib import Path

from PIL import Image

ROOT = Path(r"C:\Users\I-Dev Sow\Desktop\AndroidStudioProjects\afri_smart")
MOCK = ROOT / "instructions" / "Maquette"
OUT = ROOT / "apps" / "client_flutter" / "assets" / "images"
OUT.mkdir(parents=True, exist_ok=True)


def crop(src: str, box: tuple[int, int, int, int], name: str) -> None:
    image = Image.open(MOCK / src)
    image.crop(box).save(OUT / name, quality=92)
    print(name, image.crop(box).size)


crop("AfriSmart_website_home_page_layout_b3546cf2.jpg", (880, 88, 1376, 560), "hero_woman.jpg")
crop("AfriSmart_website_home_page_layout_b3546cf2.jpg", (1160, 690, 1376, 762), "footer_pattern.jpg")
crop("AfriSmart_sign-in_screen_UI_957e71f7.jpg", (462, 660, 500, 698), "icon_google.png")
crop("AfriSmart_sign-in_screen_UI_957e71f7.jpg", (638, 660, 676, 698), "icon_facebook.png")
crop("AfriSmart_sign-in_screen_UI_957e71f7.jpg", (362, 762, 838, 852), "auth_savanna.jpg")
crop("AfriSmart_sign_up_page_mockup_a12ddf18.jpg", (405, 736, 795, 838), "auth_village.jpg")
crop("AfriSmart_dashboard_UI_mockup_4827cad7.jpg", (818, 437, 1355, 745), "seedlings.jpg")
crop("AfriSmart_dashboard_UI_mockup_4827cad7.jpg", (118, 682, 228, 748), "africa_art.jpg")
crop("AfriSmart_agriculture_dashboard_…_a1b07647.jpg", (330, 350, 480, 470), "farm_1.jpg")
crop("AfriSmart_agriculture_dashboard_…_a1b07647.jpg", (865, 350, 1015, 470), "farm_2.jpg")
crop("Health_dashboard_UI_mockup_display_be40a7b8.jpg", (630, 220, 810, 400), "mosquito.png")
crop("UI_mockup_showing_plant_search_f0bc7d07.jpg", (295, 297, 570, 465), "plant_neem.jpg")
crop("UI_mockup_showing_plant_search_f0bc7d07.jpg", (293, 532, 515, 645), "plant_baobab.jpg")
crop("UI_mockup_showing_plant_search_f0bc7d07.jpg", (555, 532, 775, 645), "plant_hibiscus.jpg")
crop("UI_mockup_showing_plant_search_f0bc7d07.jpg", (817, 532, 1037, 645), "plant_moringa.jpg")
crop("UI_mockup_showing_plant_search_f0bc7d07.jpg", (1078, 532, 1300, 645), "plant_thym.jpg")
