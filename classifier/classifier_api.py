from fastapi import FastAPI, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, UnidentifiedImageError
from transformers import pipeline

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:8080", "http://127.0.0.1:8080"],
    allow_methods=["POST"],
)

classifier = pipeline(
    "zero-shot-image-classification",
    model="openai/clip-vit-base-patch32",
    device=-1,
)

categories = {
    "a pair of long trousers": "Pantalon",
    "a pair of shorts": "Short",
    "a t-shirt": "Haut",
    "a blouse": "Haut",
    "a skirt": "Jupe",
    "a dress": "Robe",
    "a hat": "Chapeau",
    "a baseball cap": "Casquette",
    "a jacket": "Veste",
    "a coat": "Manteau",
    "crocks": "sandale moches",
    "belt": "ceinture",
    "a sweat shirt": "sweat à capuche"
}

@app.post("/classify")
def classify(image: UploadFile):
    try:
        with Image.open(image.file) as photo:
            rgb_image = photo.convert("RGB")
    except (UnidentifiedImageError, OSError):
        raise HTTPException(status_code=400, detail="Image invalide.")

    predictions = classifier(
        rgb_image,
        candidate_labels=list(categories),
        hypothesis_template="a photo of {}.",
    )
    best_label = predictions[0]["label"]
    return {"categorie": categories[best_label]}