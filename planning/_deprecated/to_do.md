---
## ⚠️ DEPRECATED DOCUMENT
**Status:** This document is deprecated as of September 30, 2025.
**Reason:** This TODO list was for the original "AI Homework Guardian" parental monitoring tool, which has been pivoted to "ThinkFirst" professional tool.
**Current Tasks:** See `/planning/action_plan.md` for updated action items aligned with ThinkFirst strategy.
**Note:** Many technical tasks remain relevant but need reframing for professional users rather than parents/children.
---

# AI Homework Guardian - TODO Tracker

## Current Status
**Phase**: Pre-Build Validation  
**Target Launch**: [Set date - 2 weeks from start]  
**Last Updated**: [Date]

---

## Immediate Next Steps (Do First)

### 🔴 Critical Path Items
- [ ] Decide: Build validation landing page first OR start building immediately?
- [ ] Set up development environment (Node, Git, VS Code)
- [ ] Create GitHub repository
- [ ] Choose: Vanilla JS or React for extension?
- [ ] Set up Supabase project

---

## Pre-Build: Validation (Optional but Recommended)

### Landing Page & Waitlist
- [ ] Choose landing page tool (Carrd, Webflow, or custom)
- [ ] Write headline: "Is your child using AI to cheat on homework?"
- [ ] Add waitlist email form
- [ ] Create privacy policy page
- [ ] Purchase domain name
- [ ] Deploy landing page

### Marketing & Validation
- [ ] Set up Facebook Ads account
- [ ] Create ad targeting parents of teens
- [ ] Set up Google Ads account  
- [ ] Allocate $200 budget ($100 Facebook, $100 Google)
- [ ] Post in r/Parenting (introduce idea, get feedback)
- [ ] Post in r/Teachers (ask about AI cheating concerns)
- [ ] Track signups (goal: 100+)
- [ ] Survey waitlist: "What's your biggest concern about kids + AI?"

### Decision Point
- [ ] **If <50 signups after $200 spend**: Reconsider or pivot
- [ ] **If 100+ signups**: Proceed with build immediately

---

## Week 1: Extension + Backend

### Day 1: Chrome Extension Foundation
- [ ] Create `/extension` folder
- [ ] Write `manifest.json` (Manifest V3)
- [ ] Create `content-scripts/chatgpt.js`
- [ ] Implement MutationObserver for ChatGPT
- [ ] Extract prompt from user message
- [ ] Extract response from AI message
- [ ] Log to console (test)
- [ ] Load unpacked in Chrome and verify

**Blockers/Notes**:
- 

### Day 2: Multi-Platform Support
- [ ] Research Claude.ai DOM structure
- [ ] Create `content-scripts/claude.js`
- [ ] Research Gemini DOM structure
- [ ] Create `content-scripts/gemini.js`
- [ ] Research Perplexity DOM structure
- [ ] Create `content-scripts/perplexity.js`
- [ ] Abstract common logic to `utils/monitor.js`
- [ ] Test all 4 platforms
- [ ] Update manifest.json with all domains

**Blockers/Notes**:
- 

### Day 3: Background Service Worker
- [ ] Create `background/service-worker.js`
- [ ] Set up message listener (content → background)
- [ ] Implement `calculateCheatingScore()` function
- [ ] Add timestamp to conversations
- [ ] Add platform identifier
- [ ] Test with sample prompts (high/low scores)
- [ ] Log scored conversations

**Blockers/Notes**:
- 

### Day 4: Supabase Setup
- [ ] Sign up for Supabase (free tier)
- [ ] Create new project
- [ ] Run SQL to create tables:
  - [ ] `users` table
  - [ ] `children` table
  - [ ] `conversations` table
  - [ ] `alerts` table
- [ ] Enable Row Level Security (RLS)
- [ ] Create RLS policies
- [ ] Copy API keys (anon, service role)
- [ ] Test connection with Supabase client
- [ ] Insert test data

**Blockers/Notes**:
- 

### Day 5: Extension → Supabase
- [ ] Install `@supabase/supabase-js` in extension
- [ ] Create `.env` file for API keys
- [ ] Configure Supabase client in background worker
- [ ] Send conversation to Supabase after scoring
- [ ] Add error handling (try/catch)
- [ ] Implement retry logic for failed saves
- [ ] Test: ChatGPT conversation → Supabase
- [ ] Verify data in Supabase dashboard

**Blockers/Notes**:
- 

### Day 6: Authentication & Linking
- [ ] Generate unique linking code (8 chars)
- [ ] Store linking code in extension storage
- [ ] Create popup UI to display code
- [ ] Build linking endpoint in Supabase
- [ ] Test linking flow
- [ ] Handle invalid/expired codes
- [ ] Store `child_id` in extension after linking

**Blockers/Notes**:
- 

### Day 7: Pattern Detection & Alerts
- [ ] Refine scoring algorithm (add more keywords)
- [ ] Set threshold: score >60 = flag
- [ ] Create alert in database when flagged
- [ ] Add `flag_reason` text
- [ ] Test with cheating prompts (should flag)
- [ ] Test with learning prompts (should not flag)
- [ ] Tune weights to reduce false positives

**Blockers/Notes**:
- 

---

## Week 2: Dashboard + Polish

### Day 8: Dashboard Scaffold
- [ ] Run `npm create vite@latest dashboard -- --template react`
- [ ] Install Tailwind: `npm install -D tailwindcss postcss autoprefixer`
- [ ] Configure Tailwind
- [ ] Install Supabase client: `npm install @supabase/supabase-js`
- [ ] Create `/src/pages/Login.jsx`
- [ ] Create `/src/pages/Signup.jsx`
- [ ] Create `/src/pages/Dashboard.jsx`
- [ ] Implement Supabase auth (login/signup)
- [ ] Create protected route wrapper
- [ ] Deploy to Vercel (connect Git repo)

**Blockers/Notes**:
- 

### Day 9: Conversations View
- [ ] Create `/src/components/ConversationList.jsx`
- [ ] Fetch conversations from Supabase
- [ ] Display in timeline format
- [ ] Show platform badge (ChatGPT, Claude, etc.)
- [ ] Add date/time stamps
- [ ] Create conversation detail modal
- [ ] Implement filters (date, platform, flagged)
- [ ] Style with Tailwind

**Blockers/Notes**:
- 

### Day 10: Alerts & Notifications
- [ ] Create `/src/pages/Alerts.jsx`
- [ ] Fetch unviewed alerts
- [ ] Show alert count badge in nav
- [ ] Mark alerts as viewed on click
- [ ] Show full conversation context
- [ ] Display flag reason
- [ ] Style alerts (red/orange for danger)

**Blockers/Notes**:
- 

### Day 11: Email Integration
- [ ] Sign up for Resend account
- [ ] Install `resend` package
- [ ] Create email templates (React Email)
- [ ] Welcome email template
- [ ] Alert email template
- [ ] Weekly digest email template
- [ ] Set up Supabase Edge Function for emails
- [ ] Test emails (use test mode)
- [ ] Add email preferences to dashboard

**Blockers/Notes**:
- 

### Day 12: Stripe Integration
- [ ] Sign up for Stripe (test mode)
- [ ] Create products (monthly $12.99, annual $99)
- [ ] Install `@stripe/stripe-js`
- [ ] Create `/src/pages/Pricing.jsx`
- [ ] Implement Stripe Checkout
- [ ] Set up webhooks
- [ ] Handle subscription events
- [ ] Update `subscription_status` in Supabase
- [ ] Create payment wall (after trial)
- [ ] Add "Manage Subscription" link (Customer Portal)

**Blockers/Notes**:
- 

### Day 13: Polish & UX
- [ ] Create onboarding flow (after signup)
- [ ] Add empty states ("No conversations yet")
- [ ] Improve loading states (skeletons)
- [ ] Add error messages (user-friendly)
- [ ] Make fully responsive (mobile)
- [ ] Add tooltips for complex features
- [ ] Create FAQ page
- [ ] Add help text for extension setup
- [ ] Test all user flows

**Blockers/Notes**:
- 

### Day 14: Testing & Deploy
- [ ] End-to-end testing (signup → install → link → view)
- [ ] Test all 4 AI platforms
- [ ] Test flagging logic (10+ test cases)
- [ ] Test alerts and emails
- [ ] Test payment flow (Stripe test cards)
- [ ] Fix all critical bugs
- [ ] Run Lighthouse audit (target 90+)
- [ ] Add Plausible analytics
- [ ] Write README.md
- [ ] Package extension (.zip)
- [ ] Submit to Chrome Web Store
- [ ] Final production deploy (Vercel)

**Blockers/Notes**:
- 

---

## Post-Launch (Week 3+)

### Beta Testing
- [ ] Email waitlist: "We're live!"
- [ ] Onboard 10-20 beta users
- [ ] Collect daily feedback
- [ ] Monitor Sentry for errors
- [ ] Track metrics (signups, conversions)
- [ ] Fix bugs based on feedback

### Launch Prep
- [ ] Take screenshots for Product Hunt
- [ ] Record demo video (2-3 minutes)
- [ ] Write Product Hunt description
- [ ] Prepare social media posts
- [ ] Set up support email
- [ ] Write launch blog post

### Launch Day
- [ ] Post on Product Hunt (6am PT)
- [ ] Share on Twitter/X
- [ ] Share on LinkedIn
- [ ] Post in r/Parenting
- [ ] Post in r/Teachers
- [ ] Email waitlist
- [ ] Monitor and respond to comments
- [ ] Track metrics all day

---

## Backlog (Future Versions)

### V2 Features (3-6 months)
- [ ] Multiple children per account
- [ ] iOS app (React Native)
- [ ] Android app (React Native)
- [ ] Usage time limits
- [ ] Advanced ML-based detection
- [ ] Parent community features
- [ ] Weekly coaching tips
- [ ] School partnerships program

### V3+ Ideas (6-12 months)
- [ ] Social media AI filtering
- [ ] Discord/gaming protection
- [ ] AI literacy curriculum
- [ ] LMS integrations
- [ ] White-label for schools
- [ ] API for third parties

---

## Decisions to Make

### Open Questions
- [ ] Extension tech: Vanilla JS or React? ➜ **Decision**: _______
- [ ] Validation first or build first? ➜ **Decision**: _______
- [ ] How long to store conversations? ➜ **Decision**: 90 days default
- [ ] Real-time updates: WebSockets or polling? ➜ **Decision**: Supabase real-time
- [ ] Privacy level: E2E encryption or standard? ➜ **Decision**: _______

### Technical Debt
- [ ] Need better error messages in extension
- [ ] Need to handle AI platform UI changes (selectors break)
- [ ] Need to optimize dashboard for large datasets (1000+ conversations)
- [ ] Need proper logging/monitoring system
- [ ] Need automated tests (Jest/Playwright)

---

## Blockers & Issues

### Current Blockers
1. **Issue**: _______  
   **Status**: 🔴 Blocking / 🟡 In Progress / 🟢 Resolved  
   **Owner**: _______  
   **Notes**: _______

### Resolved Issues
- None yet

---

## Metrics to Track

### Development Metrics
- [ ] Lines of code written
- [ ] Features completed
- [ ] Bugs fixed
- [ ] Test coverage (goal: 70%+ by V2)

### Product Metrics (Post-Launch)
- [ ] Waitlist signups: _____ / 100 goal
- [ ] Beta users: _____ / 20 goal
- [ ] Paying customers: _____ / 50 (3-month goal)
- [ ] MRR: $_____ / $650 (3-month goal)
- [ ] Churn rate: _____% / <10% goal
- [ ] NPS score: _____ / 40+ goal

---

## Resources & Links

### Project Links
- GitHub Repo: _______
- Supabase Project: _______
- Vercel Dashboard: _______
- Stripe Dashboard: _______
- Chrome Web Store: _______
- Landing Page: _______

### Important Docs
- [PROJECT_PLAN.md](./PROJECT_PLAN.md)
- [TECH_STACK.md](./TECH_STACK.md)
- [BUILD_STEPS.md](./BUILD_STEPS.md)

### External Resources
- Chrome Extension Docs: https://developer.chrome.com/docs/extensions/
- Supabase Docs: https://supabase.com/docs
- Stripe Docs: https://stripe.com/docs
- Tailwind Docs: https://tailwindcss.com/docs

---

## Notes & Learnings

### Key Insights
- _______

### What Worked Well
- _______

### What to Improve
- _______

### Lessons for Next Project
- _______

---

**Last Updated**: [Date]  
**Next Review**: [Date]