"""
ErManower JEE Bot — FastAPI REST Backend for Flutter Mobile & Desktop Apps
===========================================================================
Exposes the Socratic AI Tutor engine, 3-Tier Adaptive Quiz Bank, and
NCERT/JEE Knowledge Bank over HTTP with CORS enabled for Android, iOS, Web,
Windows, macOS, and Linux clients.

Run locally:
    uvicorn api:app --host 0.0.0.0 --port 8000 --reload
"""

from __future__ import annotations

import base64
import logging
import os
from typing import Literal, Optional

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

load_dotenv()

from crew_orchestrator import run_crew
from database import (
    DEFAULT_NCERT_KNOWLEDGE_BANK,
    VALID_EXAMS,
    VALID_SUBJECTS,
    search_knowledge_bank,
)
from utils import parse_image

logger = logging.getLogger("ermanower.api")

app = FastAPI(
    title="ErManower JEE Bot API",
    description=(
        "REST API powering the ErManower Flutter Mobile & Desktop Tutor App "
        "for IIT-JEE (Main & Advanced), TG EAPCET, and IPE Board students."
    ),
    version="1.1.0",
)

# Allow Flutter Web, Desktop, and Mobile clients to connect
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

TutorMode = Literal[
    "explain",
    "formula",
    "trick",
    "compare",
    "mistakes",
    "mindmap",
    "proof",
]

MODE_PREFIXES: dict[str, str] = {
    "explain": "",
    "formula": "formula card for: ",
    "trick": "speed tricks and shortcuts for: ",
    "compare": "compare and contrast: ",
    "mistakes": "common exam mistakes and traps in: ",
    "mindmap": "mind map for: ",
    "proof": "step by step derivation and proof of: ",
}

# 3-Tier Adaptive Quiz Bank (mirrors main.py QUIZ_BANK without Telegram dependency)
QUIZ_BANK: list[dict] = [
    {
        "id": "q_eapcet_1",
        "tier": 1,
        "level": "Level 1 (TG EAPCET / IPE)",
        "subject": "Physics",
        "title": "Laws of Motion & Friction",
        "question": "A 5 kg block rests on a smooth horizontal surface. A force F = 20 N acts at 60° to the horizontal. What is the horizontal acceleration?",
        "options": {"A": "1.0 m/s²", "B": "2.0 m/s²", "C": "4.0 m/s²", "D": "0.5 m/s²"},
        "correct": "B",
        "hint": "Resolve force along horizontal: F_x = F · cos(60°). Then apply Newton's 2nd Law (F_x = m · a).",
        "explanation": "1. Key Concept: Horizontal component F · cos 60° accelerates the body.\n2. Formula: a = (F · cos 60°) / m\n3. Calculation: F · cos 60° = 20 · 0.5 = 10 N ➔ a = 10 / 5 = 2.0 m/s².",
    },
    {
        "id": "q_eapcet_2",
        "tier": 1,
        "level": "Level 1 (TG EAPCET / IPE)",
        "subject": "Maths",
        "title": "Vectors & 3D Geometry",
        "question": "If vector a = 2i + j - k and b = i - j + k, what is the scalar dot product a · b?",
        "options": {"A": "0 (Perpendicular)", "B": "2", "C": "-1", "D": "4"},
        "correct": "A",
        "hint": "Calculate ax·bx + ay·by + az·bz. If sum is 0, the angle between vectors is 90°.",
        "explanation": "1. Formula: a · b = (2)(1) + (1)(-1) + (-1)(1) = 2 - 1 - 1 = 0.\n2. Conclusion: Since a · b = 0, vectors are mutually perpendicular.",
    },
    {
        "id": "q_eapcet_3",
        "tier": 1,
        "level": "Level 1 (TG EAPCET / IPE)",
        "subject": "Chemistry",
        "title": "Solutions & Colligative Properties",
        "question": "Which of the following 0.1 M aqueous solutions will exhibit the MAXIMUM boiling point elevation?",
        "options": {"A": "0.1 M Glucose", "B": "0.1 M NaCl", "C": "0.1 M BaCl2", "D": "0.1 M Urea"},
        "correct": "C",
        "hint": "Elevation in boiling point deltaTb = i · Kb · m. Find which solute gives the highest van 't Hoff factor (i).",
        "explanation": "1. Key Concept: deltaTb depends on van 't Hoff factor (i).\n2. Ionization: BaCl2 dissociates into Ba2+ + 2Cl- (i = 3).\n3. Comparison: Glucose (i=1), NaCl (i=2), BaCl2 (i=3). BaCl2 gives highest boiling point.",
    },
    {
        "id": "q_jee_1",
        "tier": 2,
        "level": "Level 2 (JEE Main / NEET)",
        "subject": "Physics",
        "title": "Current Electricity (Parallel Resistance)",
        "question": "Three resistors of 2 Ω, 3 Ω, and 6 Ω are connected in parallel across a 12 V battery. What is the total current drawn from the battery?",
        "options": {"A": "6 A", "B": "12 A", "C": "4 A", "D": "2 A"},
        "correct": "B",
        "hint": "First calculate equivalent parallel resistance: 1/Req = 1/2 + 1/3 + 1/6. Then apply Ohm's law I = V / Req.",
        "explanation": "1. Parallel Req: 1/Req = 3/6 + 2/6 + 1/6 = 6/6 = 1 ➔ Req = 1 Ω.\n2. Total Current: I = V / Req = 12 V / 1 Ω = 12 A.",
    },
    {
        "id": "q_jee_2",
        "tier": 2,
        "level": "Level 2 (JEE Main / NEET)",
        "subject": "Chemistry",
        "title": "Coordination Chemistry (Crystal Field Theory)",
        "question": "What is the spin-only magnetic moment (in Bohr Magnetons) of [Fe(H2O)6]2+ ion? (Fe atomic number Z = 26)",
        "options": {"A": "2.83 BM", "B": "4.90 BM", "C": "5.92 BM", "D": "0.00 BM"},
        "correct": "B",
        "hint": "Fe(II) has 3d6 configuration. H2O is a weak field ligand (high spin), so pairing does not occur in t2g. Count unpaired electrons (n).",
        "explanation": "1. Electron configuration: Fe2+ = 3d6 (t2g4 eg2 in weak field) ➔ n = 4 unpaired electrons.\n2. Formula: μ = √(n(n + 2)) = √(4 · 6) = √24 ≈ 4.90 BM.",
    },
    {
        "id": "q_jee_3",
        "tier": 2,
        "level": "Level 2 (JEE Main / NEET)",
        "subject": "Maths",
        "title": "Calculus (Definite Integration)",
        "question": "Evaluate integral I = ∫[0 to π/2] (sin x) / (sin x + cos x) dx:",
        "options": {"A": "π", "B": "π / 2", "C": "π / 4", "D": "0"},
        "correct": "C",
        "hint": "Apply King's Property: ∫[0 to a] f(x) dx = ∫[0 to a] f(a - x) dx. Then add 2I = ∫[0 to π/2] 1 dx.",
        "explanation": "1. King's Rule: I = ∫ (cos x) / (cos x + sin x) dx.\n2. Adding: 2I = ∫[0 to π/2] 1 dx = [x][0 to π/2] = π/2.\n3. Result: I = π / 4.",
    },
    {
        "id": "q_adv_1",
        "tier": 3,
        "level": "Level 3 (JEE Advanced)",
        "subject": "Physics",
        "title": "Rotational Mechanics (Rolling without Slipping)",
        "question": "A solid cylinder and a hollow sphere of equal mass and radius roll down an inclined plane from rest without slipping. Which reaches the bottom first?",
        "options": {"A": "Solid Cylinder", "B": "Hollow Sphere", "C": "Both together", "D": "Depends on incline angle"},
        "correct": "A",
        "hint": "Acceleration down incline is a = (g · sin θ) / (1 + I / (m·R²)). The body with smaller moment of inertia ratio (I / mR²) has higher acceleration.",
        "explanation": "1. Moment of Inertia: Solid Cylinder = 1/2 mR² (k=0.5). Hollow Sphere = 2/3 mR² (k=0.67).\n2. Acceleration: a = (g sin θ) / (1 + k). Smaller k yields larger acceleration.\n3. Conclusion: Solid cylinder has higher acceleration and reaches the bottom first.",
    },
    {
        "id": "q_adv_2",
        "tier": 3,
        "level": "Level 3 (JEE Advanced)",
        "subject": "Chemistry",
        "title": "Organic Chemistry (Aromaticity & Carbocation Stability)",
        "question": "Which of the following carbocations is non-aromatic / anti-aromatic and least stable?",
        "options": {"A": "Tropylium cation (C7H7+)", "B": "Cyclopropenyl cation (C3H3+)", "C": "Cyclopentadienyl cation (C5H5+)", "D": "Benzyl cation (C7H7+)"},
        "correct": "C",
        "hint": "Check Huckel's rule: (4n + 2) pi electrons = Aromatic, (4n) pi electrons = Anti-Aromatic (highly unstable).",
        "explanation": "1. Cyclopentadienyl cation has 4 pi electrons (n=1 in 4n) in a planar conjugated ring.\n2. By Huckel's rule, 4 pi electrons = Anti-Aromatic, making it extremely unstable.",
    },
]


# ---------------------------------------------------------------------------
# Request / Response Models
# ---------------------------------------------------------------------------

class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=4000)
    mode: TutorMode = "explain"
    exam: Optional[str] = None
    subject: Optional[str] = None


class ChatResponse(BaseModel):
    reply: str
    mode: str
    exam: Optional[str] = None
    subject: Optional[str] = None
    references: list[dict] = Field(default_factory=list)


class KnowledgeItem(BaseModel):
    content: str
    metadata: dict
    score: Optional[float] = None


class KnowledgeResponse(BaseModel):
    items: list[KnowledgeItem]
    total: int


class QuizItem(BaseModel):
    id: str
    tier: int
    level: str
    subject: str
    title: str
    question: str
    options: dict[str, str]
    correct: str
    hint: str
    explanation: str


class QuizListResponse(BaseModel):
    items: list[QuizItem]
    total: int


class HealthResponse(BaseModel):
    status: str
    service: str
    has_groq_key: bool
    has_google_key: bool
    valid_exams: list[str]
    valid_subjects: list[str]


# ---------------------------------------------------------------------------
# Routes
# ---------------------------------------------------------------------------

@app.get("/api/health", response_model=HealthResponse)
def health_check() -> HealthResponse:
    """Return service health and configuration metadata (never exposes secrets)."""
    return HealthResponse(
        status="ok",
        service="ermanower-jee-bot",
        has_groq_key=bool(os.environ.get("GROQ_API_KEY")),
        has_google_key=bool(os.environ.get("GOOGLE_API_KEY")),
        valid_exams=sorted(VALID_EXAMS),
        valid_subjects=sorted(VALID_SUBJECTS),
    )


@app.post("/api/chat", response_model=ChatResponse)
def chat(request: ChatRequest) -> ChatResponse:
    """Send a student question to the ErManower Socratic Tutor engine."""
    raw_message = request.message.strip()
    if not raw_message:
        raise HTTPException(status_code=400, detail="Message cannot be empty.")

    prefix = MODE_PREFIXES.get(request.mode, "")
    context_tags: list[str] = []
    if request.exam:
        context_tags.append(f"Exam: {request.exam}")
    if request.subject:
        context_tags.append(f"Subject: {request.subject}")

    prompt = f"{prefix}{raw_message}"
    if context_tags:
        prompt = f"[{' | '.join(context_tags)}] {prompt}"

    references = search_knowledge_bank(
        query=raw_message,
        exam=request.exam if request.exam in VALID_EXAMS else None,
        subject=request.subject if request.subject in VALID_SUBJECTS else None,
        top_k=3,
    )

    try:
        reply = run_crew(prompt)
    except RuntimeError as exc:
        logger.warning("AI engine unavailable: %s", exc)
        raise HTTPException(
            status_code=503,
            detail=(
                "AI inference engine is not configured or temporarily unavailable. "
                "Ensure GROQ_API_KEY or GOOGLE_API_KEY is set on the server."
            ),
        ) from exc
    except Exception as exc:
        logger.exception("Unexpected error in /api/chat")
        raise HTTPException(status_code=500, detail=f"Tutor engine error: {exc}") from exc

    return ChatResponse(
        reply=reply,
        mode=request.mode,
        exam=request.exam,
        subject=request.subject,
        references=references,
    )


@app.get("/api/knowledge", response_model=KnowledgeResponse)
def search_knowledge(
    query: str = Query(default="", description="Search query"),
    exam: Optional[str] = Query(default=None),
    subject: Optional[str] = Query(default=None),
    top_k: int = Query(default=10, ge=1, le=50),
) -> KnowledgeResponse:
    """Search the NCERT, IIT-JEE, TG EAPCET, and IPE Board knowledge bank."""
    clean_exam = exam if exam in VALID_EXAMS else None
    clean_subject = subject if subject in VALID_SUBJECTS else None

    if not query.strip():
        results = []
        for doc in DEFAULT_NCERT_KNOWLEDGE_BANK:
            meta = doc["metadata"]
            if clean_subject and meta.get("subject") != clean_subject:
                continue
            if clean_exam and meta.get("exam") != clean_exam:
                continue
            results.append(
                KnowledgeItem(
                    content=doc["content"],
                    metadata=meta,
                    score=1.0,
                )
            )
        return KnowledgeResponse(items=results[:top_k], total=len(results))

    raw = search_knowledge_bank(
        query=query,
        exam=clean_exam,
        subject=clean_subject,
        top_k=top_k,
    )
    items = [KnowledgeItem(**item) for item in raw]
    return KnowledgeResponse(items=items, total=len(items))


@app.get("/api/quizzes", response_model=QuizListResponse)
def get_quizzes(
    tier: Optional[int] = Query(default=None, ge=1, le=3),
    subject: Optional[str] = Query(default=None),
) -> QuizListResponse:
    """Return adaptive 3-tier practice questions filtered by tier and/or subject."""
    filtered = QUIZ_BANK
    if tier is not None:
        filtered = [q for q in filtered if q["tier"] == tier]
    if subject and subject in VALID_SUBJECTS:
        filtered = [q for q in filtered if q["subject"] == subject]
    items = [QuizItem(**q) for q in filtered]
    return QuizListResponse(items=items, total=len(items))


class OcrRequest(BaseModel):
    image_base64: str = Field(..., min_length=1)
    mime_type: str = Field(default="image/jpeg")
    caption: str = Field(default="")


class OcrResponse(BaseModel):
    raw_text: str
    equations_latex: list[str] = Field(default_factory=list)
    detected_subject: Optional[str] = None
    detected_exam: Optional[str] = None
    question_summary: str
    formatted_prompt: str


@app.post("/api/ocr", response_model=OcrResponse)
def extract_image_doubt(request: OcrRequest) -> OcrResponse:
    """Extract text and equations from an uploaded question photo via Gemini Vision."""
    try:
        image_bytes = base64.b64decode(request.image_base64)
    except Exception as exc:
        raise HTTPException(status_code=400, detail="Invalid base64 image payload.") from exc

    if not image_bytes:
        raise HTTPException(status_code=400, detail="Image payload is empty.")

    if len(image_bytes) > 10 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="Image exceeds 10 MB limit.")

    vision = parse_image(image_bytes, mime_type=request.mime_type)

    parts: list[str] = []
    if request.caption.strip():
        parts.append(f"[Student Caption]: {request.caption.strip()}")
    if vision.question_summary:
        parts.append(f"[Question Summary]: {vision.question_summary}")
    if vision.raw_text:
        parts.append(f"[Extracted Text]: {vision.raw_text}")
    if vision.equations_latex:
        parts.append("[Equations]: " + " ; ".join(vision.equations_latex))

    formatted = "\n".join(parts).strip() or request.caption.strip()

    return OcrResponse(
        raw_text=vision.raw_text,
        equations_latex=vision.equations_latex,
        detected_subject=vision.detected_subject,
        detected_exam=vision.detected_exam,
        question_summary=vision.question_summary,
        formatted_prompt=formatted,
    )

