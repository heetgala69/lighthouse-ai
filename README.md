# 🔦 Lighthouse AI — Socioeconomic GPS for First-Gen Students

> **"The navigation system for students who weren't handed a map."**

**Track 2: Campus Intelligence** · Built with Claude (claude-sonnet-4-20250514)

---

## What It Does

Lighthouse AI automates the **Hidden Curriculum** of university life — the unwritten rules, secret funding sources, insider strategies, and bureaucratic workarounds that continuing-generation students absorb from family networks, but first-gen students often discover too late, if at all.

It is a **single-file, zero-dependency web application** that runs in any browser. No server. No npm. No configuration. Open the HTML file and go.

---

## Live Demo

Open `lighthouse-ai.html` directly in your browser.

---

## Features

| Module | What It Does |
|--------|-------------|
| **🔦 Onboarding** | 4-step socioeconomic intake — captures name, goal, first-gen status, income bracket, work hours, financial aid, ZIP code |
| **📊 Opportunity Hub** | AI-generated insight card, opportunity cost chart (work hours vs. GPA risk), matched scholarships |
| **🗓️ Hidden Curriculum** | Reverse-engineered timeline with hidden steps most students never find — fee waivers, secret programs, timing strategies |
| **✍️ Bureaucracy Slayer** | AI-drafted formal letters: financial aid appeals, housing waivers, grade appeals, dean's list petitions, extension requests, scholarship essays |
| **📨 Outreach Generator** | Cold email drafts to professors, alumni, recruiters, and scholarship committees — specific, authentic, non-cringe |
| **💚 Wellness Monitor** | Burnout check-in with scoring + AI-powered personalized wellness recommendations |
| **📁 Document Vault** | Critical document tracker with completion progress bar |
| **🤖 AI Advisor** | Full conversational mentor with complete student profile context |

**Gamification:** XP system, level progression, achievement badges for completing steps and engaging with features.

---

## Quick Start

```bash
# Clone the repo
git clone https://github.com/YOUR_USERNAME/lighthouse-ai.git
cd lighthouse-ai

# That's it. Open the file:
open lighthouse-ai.html
```

The app calls the Anthropic API directly from the browser using the key injected by the Claude.ai environment. To deploy standalone, add your API key to the fetch headers in the `ai()` function.

---

## File Structure

```
lighthouse-ai/
├── lighthouse-ai.html          # Complete standalone app (primary file)
├── src/
│   ├── app.jsx                 # React component version (Next.js ready)
│   ├── components/             # Modular component stubs
│   ├── lib/
│   │   ├── api.js              # Anthropic API helper
│   │   ├── timeline-data.js    # Hidden curriculum data
│   │   └── scholarships.js     # Scholarship matching logic
│   ├── hooks/
│   │   └── useProfile.js       # Student profile state hook
│   └── context/
│       └── AppContext.jsx      # Global app state
├── docs/
│   └── writeup.md              # Full project writeup
├── schema.sql                  # Supabase PostgreSQL schema
├── .env.example                # Environment variables template
├── package.json                # Next.js dependencies
└── README.md                   # This file
```

---

## Tech Stack

### Prototype (this repo — works today)
- **Zero dependencies** — single HTML file with vanilla JS
- **AI:** Direct Anthropic API calls → `claude-sonnet-4-20250514`
- **Fonts:** Cormorant Garamond + Sora (Google Fonts CDN)

### Production Path (Next.js)
```
Framework:    Next.js 15 (App Router)
Styling:      Tailwind CSS + custom design tokens
State:        React Context + useReducer
AI:           Vercel AI SDK → Anthropic Claude
Database:     Supabase (Auth + PostgreSQL + pgvector)
Deployment:   Vercel
```

---

## Database Schema (Supabase)

See `schema.sql` for full PostgreSQL schema including:
- `profiles` — student socioeconomic data
- `roadmap_steps` — personalized timeline steps
- `wellness_logs` — check-in history
- `generated_letters` — letter archive

---

## AI System Prompts

The app uses Claude with four distinct personas:

1. **Opportunity Analyst** — identifies hidden scholarships and fee waivers based on student profile
2. **Socioeconomic Expert** — generates hidden curriculum timeline steps specific to career goal
3. **Educational Advocate** — drafts formal letters for appeals and petitions
4. **Networking Coach** — writes authentic, non-generic cold outreach emails
5. **Wellness Advisor** — provides burnout-aware recommendations for first-gen-specific stressors

---

## Design System

```
Deep Navy   #0A192F  Primary background — trust, depth
Gold        #F6AD55  Primary accent — achievement, warmth  
Green       #10B981  Success, positive metrics
Slate       #8892B0  Secondary text
Purple      #818CF8  Hidden/insider steps
```

Typography: **Cormorant Garamond** (display) + **Sora** (body)

---

## Environment Variables

```env
# .env.local (for Next.js production)
ANTHROPIC_API_KEY=sk-ant-...
NEXT_PUBLIC_SUPABASE_URL=https://...supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
```

---

## Roadmap

- [ ] Supabase Auth (magic link — no password barrier for first-gen users)
- [ ] pgvector semantic search for scholarship matching
- [ ] Email/SMS deadline reminders
- [ ] University-specific resource database (by ZIP code)
- [ ] Mobile app (React Native)
- [ ] Peer network — connect first-gen students by career goal
- [ ] Integration with CommonApp, LSAC, AMCAS APIs
- [ ] Financial aid probability model (appeal success rate by school)
- [ ] Campus resource locator (food banks, emergency funds, mental health)

---

## Built With

This project was built using [Claude](https://claude.ai) (claude-sonnet-4-20250514) as both the development partner and the runtime AI powering all student-facing intelligence.

---

## License

MIT
