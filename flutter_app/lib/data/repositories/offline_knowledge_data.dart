import '../../domain/models/tutor_models.dart';

/// Curated offline NCERT / IIT-JEE / TG EAPCET / IPE reference cards so the
/// Knowledge Bank remains useful even when the backend API is unreachable.
const List<KnowledgeItem> offlineKnowledgeBank = [
  KnowledgeItem(
    subject: 'Maths',
    exam: 'JEE_MAIN',
    topic: 'Quadratic Equations',
    source: 'NCERT Class 11 / IIT-JEE',
    content:
        'Standard Form: ax² + bx + c = 0 (a ≠ 0)\n'
        'Discriminant: D = b² - 4ac\n'
        '• D > 0: Two distinct real roots\n'
        '• D = 0: Two equal real roots (x = -b / 2a)\n'
        '• D < 0: Two complex conjugate roots\n'
        "Vieta's Formulas:\n"
        '• Sum of roots: α + β = -b / a\n'
        '• Product of roots: αβ = c / a\n'
        'IIT-JEE Tip: Both roots > k iff a·f(k) > 0, D ≥ 0, and -b/2a > k.',
  ),
  KnowledgeItem(
    subject: 'Maths',
    exam: 'TG_EAPCET',
    topic: 'Coordinate Geometry',
    source: 'NCERT Class 11 / TG EAPCET',
    content:
        'Distance Formula: d = √((x₂ - x₁)² + (y₂ - y₁)²)\n'
        'Slope: m = tan(θ) = (y₂ - y₁) / (x₂ - x₁)\n'
        'Perpendicular distance from (x₁, y₁) to Ax + By + C = 0:\n'
        'p = |Ax₁ + By₁ + C| / √(A² + B²)\n'
        'Angle between pair of lines ax² + 2hxy + by² = 0:\n'
        'tan(θ) = 2√(h² - ab) / |a + b|',
  ),
  KnowledgeItem(
    subject: 'Maths',
    exam: 'JEE_ADVANCED',
    topic: 'Calculus',
    source: 'NCERT Class 12 / IIT-JEE',
    content:
        "Product Rule: (uv)' = u'v + uv'\n"
        "Quotient Rule: (u/v)' = (u'v - uv') / v²\n"
        'Key Integrals:\n'
        '• ∫ dx / (x² + a²) = (1/a) tan⁻¹(x/a) + C\n'
        '• ∫ dx / √(a² - x²) = sin⁻¹(x/a) + C\n'
        "King's Property (Definite Integrals):\n"
        '∫[a to b] f(x) dx = ∫[a to b] f(a + b - x) dx',
  ),
  KnowledgeItem(
    subject: 'Physics',
    exam: 'IPE_BOARD',
    topic: 'Laws of Motion',
    source: 'NCERT Class 11 / IPE Board',
    content:
        "Newton's Second Law: F = dp/dt = m·a\n"
        'Friction: f_s ≤ μ_s·N, f_k = μ_k·N\n'
        'Work-Energy Theorem: W_net = ΔK = ½mv_f² - ½mv_i²\n'
        'Banking of Roads: tan(θ) = v² / (r·g)\n'
        'Conservation of Momentum: Σp_i = Σp_f when F_ext = 0.',
  ),
  KnowledgeItem(
    subject: 'Physics',
    exam: 'JEE_ADVANCED',
    topic: 'Electrostatics',
    source: 'NCERT Class 12 / IIT-JEE',
    content:
        "Coulomb's Law: F = (1 / 4πε₀) · |q₁q₂| / r²\n"
        "Gauss's Law: Φ_E = ∮ E·dA = Q_enclosed / ε₀\n"
        "Capacitance: C = ε₀A / d; with dielectric: C' = K·C\n"
        'Potential inside solid non-conducting sphere (r < R):\n'
        'V(r) = (kQ / 2R³)(3R² - r²)',
  ),
  KnowledgeItem(
    subject: 'Physics',
    exam: 'TG_EAPCET',
    topic: 'Ray Optics',
    source: 'NCERT Class 12 / TG EAPCET',
    content:
        "Snell's Law: n₁ sin(i) = n₂ sin(r)\n"
        "Lens Maker's Formula: 1/f = (n - 1)(1/R₁ - 1/R₂)\n"
        'Thin Lens Formula: 1/f = 1/v - 1/u\n'
        'Critical Angle: sin(i_c) = 1/n\n'
        'Prism Formula: n = sin((A + D_m)/2) / sin(A/2)',
  ),
  KnowledgeItem(
    subject: 'Physics',
    exam: 'JEE_MAIN',
    topic: 'Modern Physics',
    source: 'NCERT Class 12 / JEE Main',
    content:
        "Einstein's Photoelectric Equation: K_max = hν - Φ₀ = h(ν - ν₀)\n"
        'de Broglie Wavelength: λ = h/p = h/(mv) = h/√(2mqV)\n'
        'Stopping Potential: eV₀ = K_max\n'
        'PYQ Note: Current depends on intensity; stopping potential depends solely on frequency.',
  ),
  KnowledgeItem(
    subject: 'Chemistry',
    exam: 'JEE_MAIN',
    topic: 'Chemical Bonding',
    source: 'NCERT Class 11 / JEE Main',
    content:
        'VSEPR Geometries:\n'
        '• sp: Linear (180°) — BeCl₂, CO₂\n'
        '• sp²: Trigonal Planar (120°) — BF₃\n'
        '• sp³: Tetrahedral (109.5°) — CH₄, NH₃ (pyramidal), H₂O (bent)\n'
        'Hybridisation Formula: H = ½ [V + M - C + A]',
  ),
  KnowledgeItem(
    subject: 'Chemistry',
    exam: 'TG_EAPCET',
    topic: 'Organic Chemistry',
    source: 'NCERT Class 12 / TG EAPCET',
    content:
        'SN1: Two-step via carbocation. Reactivity: 3° > 2° > 1°. Racemisation.\n'
        'SN2: Single-step via transition state. Reactivity: 1° > 2° > 3°. Walden inversion.\n'
        "Markovnikov's Rule: H⁺ adds to carbon with more H atoms.\n"
        'Peroxide (Anti-Markovnikov): HBr adds Br to carbon with more H atoms (free radical).',
  ),
  KnowledgeItem(
    subject: 'Chemistry',
    exam: 'JEE_MAIN',
    topic: 'Chemical Kinetics',
    source: '10-Year PYQ Trend / NCERT Class 12',
    content:
        'First Order Rate Equation: k = (2.303 / t) log₁₀([A]₀ / [A]_t)\n'
        'First Order Half-life: t₁/₂ = 0.693 / k (independent of [A]₀)\n'
        'Zero Order Half-life: t₁/₂ = [A]₀ / (2k)\n'
        'Arrhenius Equation: log₁₀(k₂/k₁) = (E_a / 2.303R)(1/T₁ - 1/T₂)',
  ),
];
