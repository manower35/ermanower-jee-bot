import '../../domain/models/tutor_models.dart';

/// Bundled offline snapshot of the 3-tier adaptive QUIZ_BANK from `api.py`
/// so students can practice anytime even without a server connection.
const List<QuizQuestion> offlineQuizBank = [
  QuizQuestion(
    id: 'q_eapcet_1',
    tier: 1,
    level: 'Level 1 (TG EAPCET / IPE)',
    subject: 'Physics',
    title: 'Laws of Motion & Friction',
    question:
        'A 5 kg block rests on a smooth horizontal surface. A force F = 20 N '
        'acts at 60° to the horizontal. What is the horizontal acceleration?',
    options: {'A': '1.0 m/s²', 'B': '2.0 m/s²', 'C': '4.0 m/s²', 'D': '0.5 m/s²'},
    correct: 'B',
    hint:
        "Resolve force along horizontal: F_x = F · cos(60°). Then apply Newton's 2nd Law (F_x = m · a).",
    explanation:
        '1. Key Concept: Horizontal component F · cos 60° accelerates the body.\n'
        '2. Formula: a = (F · cos 60°) / m\n'
        '3. Calculation: F · cos 60° = 20 · 0.5 = 10 N → a = 10 / 5 = 2.0 m/s².',
  ),
  QuizQuestion(
    id: 'q_eapcet_2',
    tier: 1,
    level: 'Level 1 (TG EAPCET / IPE)',
    subject: 'Maths',
    title: 'Vectors & 3D Geometry',
    question:
        'If vector a = 2i + j - k and b = i - j + k, what is the scalar dot product a · b?',
    options: {'A': '0 (Perpendicular)', 'B': '2', 'C': '-1', 'D': '4'},
    correct: 'A',
    hint:
        'Calculate ax·bx + ay·by + az·bz. If sum is 0, the angle between vectors is 90°.',
    explanation:
        '1. Formula: a · b = (2)(1) + (1)(-1) + (-1)(1) = 2 - 1 - 1 = 0.\n'
        '2. Conclusion: Since a · b = 0, vectors are mutually perpendicular.',
  ),
  QuizQuestion(
    id: 'q_eapcet_3',
    tier: 1,
    level: 'Level 1 (TG EAPCET / IPE)',
    subject: 'Chemistry',
    title: 'Solutions & Colligative Properties',
    question:
        'Which of the following 0.1 M aqueous solutions will exhibit the MAXIMUM boiling point elevation?',
    options: {
      'A': '0.1 M Glucose',
      'B': '0.1 M NaCl',
      'C': '0.1 M BaCl2',
      'D': '0.1 M Urea',
    },
    correct: 'C',
    hint:
        "Elevation in boiling point ΔTb = i · Kb · m. Find which solute gives the highest van 't Hoff factor (i).",
    explanation:
        "1. Key Concept: ΔTb depends on van 't Hoff factor (i).\n"
        '2. Ionization: BaCl2 dissociates into Ba²⁺ + 2Cl⁻ (i = 3).\n'
        '3. Comparison: Glucose (i=1), NaCl (i=2), BaCl2 (i=3). BaCl2 gives highest boiling point.',
  ),
  QuizQuestion(
    id: 'q_jee_1',
    tier: 2,
    level: 'Level 2 (JEE Main / NEET)',
    subject: 'Physics',
    title: 'Current Electricity (Parallel Resistance)',
    question:
        'Three resistors of 2 Ω, 3 Ω, and 6 Ω are connected in parallel across a 12 V battery. '
        'What is the total current drawn from the battery?',
    options: {'A': '6 A', 'B': '12 A', 'C': '4 A', 'D': '2 A'},
    correct: 'B',
    hint:
        "First calculate equivalent parallel resistance: 1/Req = 1/2 + 1/3 + 1/6. Then apply Ohm's law I = V / Req.",
    explanation:
        '1. Parallel Req: 1/Req = 3/6 + 2/6 + 1/6 = 6/6 = 1 → Req = 1 Ω.\n'
        '2. Total Current: I = V / Req = 12 V / 1 Ω = 12 A.',
  ),
  QuizQuestion(
    id: 'q_jee_2',
    tier: 2,
    level: 'Level 2 (JEE Main / NEET)',
    subject: 'Chemistry',
    title: 'Coordination Chemistry (Crystal Field Theory)',
    question:
        'What is the spin-only magnetic moment (in Bohr Magnetons) of [Fe(H2O)6]²⁺ ion? (Fe Z = 26)',
    options: {'A': '2.83 BM', 'B': '4.90 BM', 'C': '5.92 BM', 'D': '0.00 BM'},
    correct: 'B',
    hint:
        'Fe(II) has 3d⁶ configuration. H2O is a weak field ligand (high spin), so pairing does not occur in t2g. Count unpaired electrons (n).',
    explanation:
        '1. Configuration: Fe²⁺ = 3d⁶ (t2g⁴ eg² in weak field) → n = 4 unpaired electrons.\n'
        '2. Formula: μ = √(n(n + 2)) = √(4 · 6) = √24 ≈ 4.90 BM.',
  ),
  QuizQuestion(
    id: 'q_jee_3',
    tier: 2,
    level: 'Level 2 (JEE Main / NEET)',
    subject: 'Maths',
    title: 'Calculus (Definite Integration)',
    question:
        'Evaluate integral I = ∫[0 to π/2] (sin x) / (sin x + cos x) dx:',
    options: {'A': 'π', 'B': 'π / 2', 'C': 'π / 4', 'D': '0'},
    correct: 'C',
    hint:
        "Apply King's Property: ∫[0 to a] f(x) dx = ∫[0 to a] f(a - x) dx. Then add 2I = ∫[0 to π/2] 1 dx.",
    explanation:
        "1. King's Rule: I = ∫ (cos x) / (cos x + sin x) dx.\n"
        '2. Adding: 2I = ∫[0 to π/2] 1 dx = π/2.\n'
        '3. Result: I = π / 4.',
  ),
  QuizQuestion(
    id: 'q_adv_1',
    tier: 3,
    level: 'Level 3 (JEE Advanced)',
    subject: 'Physics',
    title: 'Rotational Mechanics (Rolling without Slipping)',
    question:
        'A solid cylinder and a hollow sphere of equal mass and radius roll down an inclined plane '
        'from rest without slipping. Which reaches the bottom first?',
    options: {
      'A': 'Solid Cylinder',
      'B': 'Hollow Sphere',
      'C': 'Both together',
      'D': 'Depends on incline angle',
    },
    correct: 'A',
    hint:
        'Acceleration down incline is a = (g · sin θ) / (1 + I / (m·R²)). Smaller moment of inertia ratio gives higher acceleration.',
    explanation:
        '1. Moment of Inertia ratio k = I/mR²: Solid Cylinder = 0.5, Hollow Sphere = 0.67.\n'
        '2. Acceleration: a = (g sin θ) / (1 + k). Smaller k yields larger acceleration.\n'
        '3. Conclusion: Solid cylinder reaches the bottom first.',
  ),
  QuizQuestion(
    id: 'q_adv_2',
    tier: 3,
    level: 'Level 3 (JEE Advanced)',
    subject: 'Chemistry',
    title: 'Organic Chemistry (Aromaticity)',
    question:
        'Which of the following carbocations is anti-aromatic and least stable?',
    options: {
      'A': 'Tropylium cation (C7H7+)',
      'B': 'Cyclopropenyl cation (C3H3+)',
      'C': 'Cyclopentadienyl cation (C5H5+)',
      'D': 'Benzyl cation (C7H7+)',
    },
    correct: 'C',
    hint:
        "Check Hückel's rule: (4n + 2) π electrons = Aromatic, (4n) π electrons = Anti-Aromatic (highly unstable).",
    explanation:
        '1. Cyclopentadienyl cation has 4 π electrons (n=1 in 4n) in a planar conjugated ring.\n'
        "2. By Hückel's rule, 4 π electrons = Anti-Aromatic, making it extremely unstable.",
  ),
];
