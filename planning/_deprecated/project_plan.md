---
## ⚠️ DEPRECATED DOCUMENT
**Status:** This document is deprecated as of September 30, 2025.
**Reason:** This document describes the original "AI Homework Guardian" parental monitoring concept, which has been replaced by "ThinkFirst" - a professional cognitive fitness tool for knowledge workers.
**Current Strategy:** See `/planning/master_plan.md` for the updated product strategy focused on empowering professionals to maintain cognitive sharpness while using AI.
**Note:** Kept for reference only. Some concepts may be useful for future educational/parental features.
---

# AI Homework Guardian - Project Plan

## Problem Statement
Parents want visibility into their children's AI tool usage for homework without completely blocking access. They need to understand if kids are using AI to learn or to cheat, but current parental controls offer no AI-specific monitoring.

## Solution Overview
AI Homework Guardian is a Chrome browser extension paired with a parent dashboard that monitors children's interactions with AI tools (ChatGPT, Claude, Gemini, Perplexity) and provides intelligent alerts about potentially concerning usage patterns.

## Target Market
- Primary: Parents of middle/high school students (ages 11-18)
- Secondary: Schools and educational institutions
- Initial focus: Tech-savvy parents concerned about academic integrity

## Core Value Proposition
"See every AI conversation your child has - guide them to use AI responsibly, not dishonestly."

## V1 Features (MVP)

### 1. Browser Extension
- Monitors AI tool usage across major platforms
- Captures prompts and responses
- Runs silently in background
- Sends data to parent dashboard
- Works with: ChatGPT, Claude, Gemini, Perplexity

### 2. Parent Dashboard (Web App)
- Timeline view of all AI interactions
- Click to expand and read full conversations
- Weekly email digests
- Simple, clean interface

### 3. Smart Alert System
**Red Flags (Cheating Indicators):**
- "Write my essay/homework/assignment"
- "Solve this problem [with answer expected]"
- "Answer these questions" (multiple assignments)
- Copy-paste of assignment instructions

**Green Flags (Acceptable Use):**
- "Explain this concept"
- "Help me understand"
- "What does X mean"
- "Can you break this down"

### 4. Basic Authentication & Account Management
- Parent account creation
- Unique linking code for extension
- Single child profile per account (V1 limitation)

## What We're NOT Building in V1
- ❌ Mobile apps (browser extension only)
- ❌ Screen time limits or blocking features
- ❌ Advanced ML/AI detection (using pattern matching)
- ❌ Multiple children per account
- ❌ School/district integrations
- ❌ Real-time intervention or blocking
- ❌ Social media or gaming monitoring

## User Flow

### Setup (5 minutes)
1. Parent visits website and creates account
2. Downloads Chrome extension
3. Installs extension on child's computer
4. Extension shows unique linking code
5. Parent enters code on dashboard to link
6. Monitoring begins immediately

### Daily Operation
1. Child uses AI tools for homework
2. Extension captures conversations automatically
3. Data sent to parent dashboard
4. Alerts generated for suspicious patterns
5. Parent reviews and addresses with child
6. Weekly summary email sent

## Privacy & Transparency Approach
- **Transparent monitoring**: Child knows extension is installed
- **Privacy-first**: Only store minimum data needed for alerts
- **Parent control**: Can view, export, or delete all data
- **Encryption**: All conversations encrypted in transit
- **Clear policy**: Detailed privacy policy on website

## Monetization Strategy

### Pricing
- **Free Trial**: 7 days, full features
- **Monthly**: $12.99/month
- **Annual**: $99/year (save $56)

### Payment Processing
- Stripe integration
- Payment required after trial
- Simple cancellation process

### Future Pricing Tiers (V2+)
- Family Plan: $24.99/month (up to 4 kids)
- School Plan: Custom pricing per student

## Success Metrics (First 3 Months)
- 50 paying customers = $650 MRR
- <10% monthly churn rate
- NPS score >40
- 100+ waitlist signups before launch
- 20% free trial → paid conversion

## V2 Roadmap (3-6 Months)
1. Multiple children per account
2. Mobile app (iOS/Android)
3. Usage limits and time restrictions
4. Advanced "learning vs cheating" AI detection
5. Parent community features
6. School partnership program
7. Weekly coaching tips for parents

## V3+ Vision (6-12 Months)
- Social media AI content filtering
- Gaming/Discord AI protection
- AI literacy curriculum for kids
- Integration with school LMS systems
- White-label solution for schools
- API for third-party integrations

## Key Risks & Mitigation

### Risk 1: Parents find it too invasive
**Mitigation**: Position as transparency tool, not spy tool. Emphasize building trust and open communication.

### Risk 2: Kids find workarounds
**Mitigation**: Admin password protection, tamper detection in V2. Accept some circumvention in V1.

### Risk 3: AI platforms block scraping
**Mitigation**: Use ethical data capture methods, diversify across platforms, plan API integrations.

### Risk 4: Market education needed
**Mitigation**: Content marketing, parent education webinars, school partnerships.

## Go-to-Market Strategy

### Pre-Launch
- Landing page with waitlist (validate demand)
- Target: 100+ signups before building
- Facebook/Google ads to parent groups
- Budget: $200 for validation

### Launch (Month 1)
- Product Hunt launch
- Parenting subreddits (r/Parenting, r/homeschool)
- Facebook parent groups
- Education newsletters (EdSurge, etc.)

### Growth (Months 2-3)
- Content marketing (blog posts on AI + education)
- YouTube testimonials from beta parents
- School district outreach
- Partnership with education influencers

## Competition Analysis

### Direct Competitors
- Bark, Qustodio (general monitoring, weak AI features)
- Net Nanny (no AI-specific features)
- Very few AI-specific solutions exist

### Competitive Advantages
- **First-mover**: AI homework monitoring is new category
- **Specialized**: Focused on AI, not general web filtering
- **Educational framing**: Help kids learn, not just restrict
- **Pattern detection**: Smart alerts, not just logs

## Team & Resources Needed

### V1 (2-week build)
- 1 developer (can build solo with Claude Code)
- Design: Use Tailwind components (no designer needed)
- Marketing: DIY landing page (Carrd/Webflow)

### V2+ (if traction)
- Full-stack developer
- UI/UX designer
- Content marketer
- Customer support (part-time)

## Timeline Summary
- **Week -1**: Validation (landing page, ads, waitlist)
- **Weeks 1-2**: Build MVP
- **Week 3**: Beta testing with waitlist users
- **Week 4**: Launch and initial marketing
- **Months 2-3**: Iterate based on feedback, grow to 50 customers