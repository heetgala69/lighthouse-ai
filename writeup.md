# Lighthouse AI — Project Writeup
## Track 2: Campus Intelligence

---

## Project Name & Tagline

**Lighthouse AI**
*"The navigation system for students who weren't handed a map."*

---

## Who You Built This For — And Why They Need It

Lighthouse AI is built for **non-traditional and first-generation college students** — the 56% of American college students who are the first in their family to pursue a four-year degree.

These students are statistically more likely to drop out, graduate with more debt, and miss out on financial aid and career opportunities that their continuing-generation peers access almost automatically — not because they are less capable, but because they lack access to the **informal knowledge networks** that make navigating higher education tractable.

This informal knowledge has a name in academic sociology: the **Hidden Curriculum**. It includes things like:

- LSAC fee waivers that eliminate $2,000+ in law school application costs — most eligible students never apply
- AAMC Fee Assistance Programs that reduce MCAT costs from $335 to $130 — same story
- Pre-law and pre-med societies that function as informal scholarship pipelines
- The exact timing of when to approach professors for letters of recommendation
- How to negotiate financial aid award letters
- That "sticker price" at most top graduate programs is almost never the real cost

A continuing-generation student absorbs this knowledge at the dinner table, through family friends, through alumni networks their parents navigated before them. A first-gen student has to discover it themselves — usually too late, and usually by accident.

**Lighthouse AI automates that discovery.** It ingests a student's socioeconomic profile at onboarding — income bracket, work hours, career goal, ZIP code, financial aid package — and immediately surfaces the hidden opportunities, personalized timelines, and bureaucratic tools their background has prepared them to miss.

The population this serves is large (33M+ first-gen students currently enrolled in the US), underserved by existing EdTech (which tends to serve students who can already pay for it), and meaningfully impacted by relatively small interventions. A single LSAC fee waiver or a first successful financial aid appeal can change a student's trajectory.

---

## How We Used Claude / AI in the Project

Claude (claude-sonnet-4-20250514) is both the **development partner** and the **runtime intelligence** powering every student-facing feature.

### As Development Partner

The entire application was scaffolded, designed, and iterated in conversation with Claude. This included:

- **Architecture decisions** — Claude suggested the single-file HTML approach for the prototype, correctly identifying that removing the npm/node barrier was critical for a demo that needed to run anywhere without setup
- **UX design** — the 4-step onboarding flow, the sidebar navigation structure, and the gamification (XP + badges) were all designed collaboratively
- **Data curation** — Claude identified the specific hidden opportunities in each career track (LSAC fee waivers, 171Prep scholarships, AAMC FAP, GitHub Student Pack, Consortium Fellowships) and wrote the descriptions with the specificity that makes them actionable
- **Code generation** — the full application codebase, including the SVG chart, timeline rendering, wellness scoring algorithm, and all AI API integration code

### As Runtime Intelligence

Five distinct Claude personas power the live application:

**1. Opportunity Analyst** (Dashboard)
Given a student's socioeconomic profile, generates a single high-signal insight: exact earnings, quantified GPA risk, and one specific scholarship with match probability. The prompt forces specificity — vague advice is worse than no advice for this population.

**2. Socioeconomic Expert** (Timeline — Regenerate)
Generates hidden curriculum steps for a given career goal, constrained to return structured JSON. The system prompt explicitly forbids generic advice and demands focus on things "most students don't know" — fee waivers, insider programs, timing strategies.

**3. Educational Advocate** (Bureaucracy Slayer)
Drafts formal letters for financial aid appeals, housing waivers, grade disputes. Uses a professional persona with 20 years of experience. The prompt specifies formal tone, bracket placeholders, and a specific closing attribution — because the output needs to be usable as-is with minimal editing.

**4. Networking Coach** (Outreach Generator)
Writes cold outreach emails with a hard constraint: under 150 words, include a subject line, reference something specific, frame first-gen status as a strength rather than a sympathy play. The word limit is intentional — most first-gen students write emails that are too long and get ignored.

**5. Wellness Advisor** (Wellness Monitor)
Given a student's check-in responses, generates 2–3 micro-interventions under 10 minutes each. The system prompt explicitly names first-gen-specific stressors (financial pressure, imposter syndrome, family obligations) to prevent generic wellness advice.

**6. AI Advisor** (Chat)
A conversational mentor with the full student profile embedded in context. Maintains conversation history across turns. Constrained to 3 paragraphs maximum — this is a mentor who respects the student's time.

---

## What Could Go Wrong — And How We Addressed It

### 1. AI Gives Generic, Useless Advice
**Risk:** The AI generates advice like "apply for scholarships" or "talk to your advisor" — information the student already knows.

**How addressed:** Every system prompt explicitly bans generic advice. The Opportunity Analyst is forced to name a specific scholarship. The Timeline generator is explicitly told to focus on things "most students don't know." The Outreach Generator has a word limit that forces specificity. We tested prompt versions against this failure mode and iterated until the outputs were reliably specific.

### 2. AI Halluccinates Scholarship Details
**Risk:** Claude invents a scholarship that doesn't exist, or misquotes eligibility requirements.

**How addressed:** The hardcoded scholarship data in the app (Jack Kent Cooke, Gates Millennium, LSAC fee waivers, etc.) was researched and verified. The AI-generated content is framed as "opportunities to investigate" rather than confirmed facts. The prompts ask Claude to reason from the student's profile rather than recall from training data. In production, we would add a fact-checking layer that validates named programs against a verified database before displaying them.

### 3. Privacy — Sensitive Financial Data
**Risk:** Students are asked to share income, work hours, and financial situation. This data is transmitted to the Anthropic API.

**How addressed:** In the prototype, all data lives only in the browser — there's no database, no server, no persistence. For production, the Supabase schema uses row-level security ensuring users can only access their own data. The `.env.example` explicitly warns never to commit API keys. For a launched product, we would add an explicit privacy policy, data minimization (only send what the AI needs for each call), and consider on-device inference for the most sensitive financial fields.

### 4. Bureaucracy Slayer Outputs Bad Legal Advice
**Risk:** A student sends an AI-generated appeal letter that makes their situation worse — citing policies that don't apply, using the wrong tone, or making claims that backfire.

**How addressed:** The Bureaucracy Slayer uses bracket placeholders (`[University Name]`, `[Specific Circumstance]`) that force the student to read and personalize the letter before sending. The persona is an "Educational Advocate" rather than an attorney — the framing signals the letter is a starting draft, not a legal document. A disclaimer could be added in production. The formal tone and professional structure of the output are intentionally calibrated to work across most university bureaucratic contexts.

### 5. Wellness Advice Could Be Harmful
**Risk:** A student in crisis gets a generic wellness recommendation instead of being directed to crisis resources.

**How addressed:** The Wellness Monitor is a check-in tool, not a clinical assessment. The prompts are scoped to productivity and burnout rather than clinical mental health. The UI does not ask about suicidal ideation or crisis states. For production, we would add a crisis detection layer: if responses indicate extreme scores (stress 9–10, sleep <4 hours) the app would surface campus counseling and crisis hotline information before showing the AI-generated recommendations.

### 6. Works-Hours Slider Is Just One Input
**Risk:** The opportunity cost model (work hours → GPA risk) oversimplifies a complex relationship.

**How addressed:** We are explicit in the UI that this is a model, not a prediction. The chart shows directional risk rather than precise GPA point drops. The slider is a tool for reflection ("if I added 5 more hours, what might that cost me academically?") rather than a calculator. In production, we would calibrate the risk curve against actual retention data from partner universities.

---

## What We'd Build Next With More Time

### Immediate (1–2 weeks)

**1. Supabase Auth + Persistence**
The prototype loses all data on page refresh. Adding magic-link authentication (no password — lower barrier for first-gen users who may distrust password managers) and Supabase persistence would transform this from a demo into a tool students could actually return to over their four years.

**2. Email/SMS Deadline Reminders**
The Hidden Curriculum Timeline has deadlines. A student who sets a step to "mark complete" could opt into an email reminder 2 weeks before the deadline. This transforms the app from a discovery tool into an accountability system.

**3. Verified Scholarship Database**
Replace the hardcoded scholarship list with a live, verified database. Each entry would include eligibility logic (first-gen: yes, income: under $60K, GPA: 3.0+) so matches are computed dynamically against the student's profile rather than shown generically.

### Medium Term (1–3 months)

**4. pgvector Semantic Scholarship Matching**
Embed student profiles and scholarship descriptions using the Anthropic Embeddings API, store in Supabase with pgvector, and compute semantic similarity matches. This would surface obscure local scholarships and hyperspecific funding sources that keyword matching misses.

**5. University-Specific Resource Locator**
Build a ZIP-code-indexed database of campus resources: food pantries, emergency funds, mental health clinics, legal aid offices, childcare subsidies. First-gen students often don't know these exist. This is the "resource desert vs. opportunity zone" feature from the original brief.

**6. Financial Aid Appeal Outcome Tracking**
Let students log the outcome of Bureaucracy Slayer letters. Over time, this builds a dataset of which letter strategies work at which schools — a feedback loop that makes the AI better with real outcome data.

### Longer Term (3–12 months)

**7. Peer Network**
Connect students by career goal and year. A Freshman pre-law student can see what opportunities a Junior pre-law student just completed. First-gen alumni can volunteer as mentors. This recreates the informal knowledge network that continuing-gen students have by default.

**8. Institutional Partnerships**
Partner with university first-gen offices to white-label Lighthouse for their student population. The data generated (in aggregate, anonymized) is valuable to institutions trying to improve first-gen retention. The student-facing product is free; the institutional analytics layer is the revenue model.

**9. CommonApp / LSAC / AMCAS API Integration**
When a student is ready to apply, pre-populate application forms using their Lighthouse profile. The Personal Statement generator could draft essays directly for specific scholarship prompts. The Outreach Generator could pull from the student's actual research experience listed in their profile.

**10. Mobile App**
The target user is a college student. College students live on their phones. A React Native app with push notifications for deadlines and a simplified check-in widget would dramatically improve retention and daily engagement.

---

## Closing Note

The hidden curriculum is real, it is consequential, and it is not equally distributed. The students who most need this information are the least likely to encounter it through traditional channels. Lighthouse AI is an attempt to change that — to use AI not to generate content for people who already have access to information, but to democratize access to the specific, actionable knowledge that changes trajectories for the students who need it most.
