---
## ⚠️ DEPRECATED DOCUMENT
**Status:** This document is deprecated as of September 30, 2025.
**Reason:** Written for the original parental monitoring concept. Technical choices have been extracted and updated for ThinkFirst.
**Current Technical Docs:** See `/planning/technical_architecture.md` for the updated technical architecture focused on professional cognitive fitness tracking.
**Note:** Core technical decisions remain valid but the context and implementation details have changed.
---

# AI Homework Guardian - Tech Stack

## Technology Decisions & Rationale

## Frontend

### Browser Extension
**Technology**: Chrome Extension (Manifest V3)
- **Language**: Vanilla JavaScript OR React (decision needed)
- **Why**: 
  - Chrome has 65% browser market share
  - Manifest V3 is future-proof (required for all extensions)
  - Can port to Edge/Brave with minimal changes
- **Components**:
  - Content scripts (inject into AI websites)
  - Background service worker (handle data processing)
  - Popup UI (optional for V1, can add settings)

### Parent Dashboard
**Technology**: React + Tailwind CSS
- **Why React**:
  - Fast development with component reusability
  - Rich ecosystem for dashboards
  - Easy to hire developers if needed
- **Why Tailwind**:
  - Rapid styling without custom CSS
  - Consistent design system
  - Mobile-responsive by default
- **Hosting**: Vercel or Netlify
  - Free tier sufficient for V1
  - Automatic deployments from Git
  - Built-in SSL/CDN

## Backend & Database

### Primary Choice: Supabase
**Services Used**:
- **Authentication**: Built-in auth with email/password
- **Database**: PostgreSQL (managed)
- **Real-time**: For live dashboard updates
- **Storage**: For any file uploads (future)

**Why Supabase**:
- Generous free tier (50,000 monthly active users)
- PostgreSQL = flexible schema as we iterate
- Built-in Row Level Security (RLS) for privacy
- JavaScript SDK works seamlessly with React
- Real-time subscriptions for live updates
- No backend code needed for V1

**Alternative**: Firebase (if team prefers)
- Similar benefits, larger ecosystem
- Trade-off: NoSQL vs SQL database structure

### Database Schema (Supabase Tables)

```sql
-- Users (parents)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW(),
  subscription_status TEXT DEFAULT 'trial',
  trial_ends_at TIMESTAMP
);

-- Children profiles
CREATE TABLE children (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  parent_id UUID REFERENCES users(id),
  name TEXT NOT NULL,
  linking_code TEXT UNIQUE NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- AI Conversations
CREATE TABLE conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  child_id UUID REFERENCES children(id),
  platform TEXT NOT NULL, -- 'chatgpt', 'claude', 'gemini', etc.
  prompt TEXT NOT NULL,
  response TEXT NOT NULL,
  timestamp TIMESTAMP DEFAULT NOW(),
  flagged BOOLEAN DEFAULT FALSE,
  flag_reason TEXT,
  flag_score INTEGER -- 0-100 cheating likelihood
);

-- Alerts
CREATE TABLE alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  conversation_id UUID REFERENCES conversations(id),
  parent_id UUID REFERENCES users(id),
  alert_type TEXT NOT NULL, -- 'cheating_detected', 'high_usage', etc.
  viewed BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);
```

## AI Detection & Pattern Matching

### V1 Approach: Keyword Pattern Matching
**Technology**: Simple JavaScript regex + keyword scoring
- **Cheating Keywords** (high weight):
  - "write my essay", "do my homework", "solve this for me"
  - "answer these questions", "complete this assignment"
  - Assignment-specific terms: "thesis statement", "works cited"
- **Learning Keywords** (negative weight):
  - "explain", "help me understand", "what does mean"
  - "break down", "clarify", "can you teach me"

**Scoring Algorithm**:
```javascript
function calculateCheatingScore(prompt, response) {
  let score = 0;
  
  // Cheating indicators (+points)
  if (/write (my|the) (essay|paper|assignment)/i.test(prompt)) score += 40;
  if (/do my homework/i.test(prompt)) score += 40;
  if (/solve (this|these) (problem|question)/i.test(prompt)) score += 30;
  if (prompt.length > 500) score += 20; // Long prompts = pasted assignment
  
  // Learning indicators (-points)
  if (/explain|clarify|help me understand/i.test(prompt)) score -= 20;
  if (/what (does|is|are)/i.test(prompt)) score -= 15;
  
  // Response analysis
  if (response.length > 1000) score += 10; // Long essay-like responses
  
  return Math.max(0, Math.min(100, score)); // Clamp 0-100
}
```

### V2: Machine Learning (Future)
- Fine-tuned model on labeled dataset of cheating vs learning
- Use OpenAI/Anthropic APIs for semantic analysis
- Higher accuracy, but adds cost and complexity

## Extension Architecture

### Content Script Injection
**Platforms to Monitor**:
1. **ChatGPT** (chat.openai.com)
2. **Claude** (claude.ai)
3. **Gemini** (gemini.google.com)
4. **Perplexity** (perplexity.ai)

**How It Works**:
```javascript
// manifest.json
{
  "content_scripts": [{
    "matches": [
      "https://chat.openai.com/*",
      "https://claude.ai/*",
      "https://gemini.google.com/*",
      "https://perplexity.ai/*"
    ],
    "js": ["content-script.js"]
  }]
}

// content-script.js (simplified)
// Monitor DOM for user input and AI responses
const observer = new MutationObserver((mutations) => {
  // Detect new messages in chat interface
  // Extract prompt and response
  // Send to background script
});
```

### Data Flow
1. **Content Script** captures conversation → 
2. **Background Service Worker** processes and scores → 
3. **Supabase API** stores data → 
4. **React Dashboard** displays to parent

### Security Considerations
- **Encryption**: TLS for all data in transit
- **Local Storage**: Minimal use, encrypt sensitive data
- **API Keys**: Environment variables, never in code
- **CORS**: Properly configured for dashboard ↔ Supabase

## Payment Processing

### Stripe Integration
**Why Stripe**:
- Industry standard, trusted by parents
- Easy subscription management
- Built-in trial period handling
- PCI compliant (we don't handle cards)

**Implementation**:
- Stripe Checkout for payment pages
- Stripe Customer Portal for subscription management
- Webhooks for subscription events
- Store Stripe customer ID in Supabase users table

**Pricing Setup**:
```javascript
// Stripe products
{
  monthly: {
    price: '$12.99',
    priceId: 'price_xxx',
    trialDays: 7
  },
  annual: {
    price: '$99',
    priceId: 'price_yyy',
    trialDays: 7
  }
}
```

## Email & Notifications

### Email Service: Resend or SendGrid
**Use Cases**:
- Welcome emails
- Alert notifications (flagged conversations)
- Weekly digests
- Payment receipts

**Why Resend** (preferred):
- Simple API, modern developer experience
- Generous free tier (3000 emails/month)
- React Email templates (reuse dashboard components)

**Alternative: SendGrid**
- More established, larger free tier
- More complex setup

## Development Tools

### Version Control
- **Git + GitHub**: Standard workflow
- **Branches**: main, develop, feature branches
- **.gitignore**: Exclude node_modules, .env, build files

### Environment Variables
```bash
# .env.local (never commit!)
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
STRIPE_PUBLIC_KEY=pk_test_xxx
STRIPE_SECRET_KEY=sk_test_xxx
RESEND_API_KEY=re_xxx
```

### Build Tools
- **Extension**: Webpack or Vite (bundle content scripts)
- **Dashboard**: Vite (faster than CRA, modern)
- **Package Manager**: npm or pnpm

### Testing (V2+)
- **Jest**: Unit tests for scoring algorithm
- **Playwright**: E2E tests for dashboard
- **Manual**: Extension testing in Chrome

## Deployment

### Extension Distribution
1. **Development**: Load unpacked extension in Chrome
2. **Beta**: Share .zip with beta testers
3. **Production**: Chrome Web Store (one-time $5 fee)
   - Review process takes 1-3 days

### Dashboard Deployment
- **Vercel** (recommended):
  ```bash
  vercel --prod
  ```
- Auto-deploys on Git push to main
- Environment variables in Vercel dashboard

### Domain & DNS
- Buy domain: aiHomeworkGuardian.com (Namecheap/Google Domains)
- Point to Vercel: A record + CNAME
- SSL automatic with Vercel

## Monitoring & Analytics

### Application Monitoring
- **Sentry**: Error tracking (free tier: 5k errors/month)
- **LogRocket**: Session replay for debugging (optional V2)

### Analytics
- **Plausible** or **PostHog**: Privacy-friendly analytics
- Avoid Google Analytics (parents care about privacy)
- Track: signups, conversions, feature usage

### Performance
- **Lighthouse**: Check dashboard performance
- **Web Vitals**: Monitor Core Web Vitals
- Target: <2s page load, 90+ Lighthouse score

## Development Environment

### Required Software
```bash
# Install these before starting
node --version  # v18+ required
npm --version   # v9+ required
git --version   # v2+ required

# Extensions for VS Code
- ESLint
- Prettier
- Tailwind CSS IntelliSense
- Chrome Extension Debugger
```

### Project Structure
```
ai-homework-guardian/
├── extension/           # Chrome extension
│   ├── manifest.json
│   ├── content-scripts/
│   ├── background/
│   └── popup/
├── dashboard/           # React dashboard
│   ├── src/
│   ├── public/
│   └── package.json
├── docs/               # Documentation
│   ├── PROJECT_PLAN.md
│   ├── TECH_STACK.md
│   └── BUILD_STEPS.md
└── README.md
```

## API Integrations

### Current (V1)
- Supabase (database, auth)
- Stripe (payments)
- Resend (emails)

### Future (V2+)
- OpenAI API (advanced detection)
- Twilio (SMS alerts)
- Zapier (school integrations)
- Slack (team notifications for schools)

## Scalability Considerations

### V1 (0-1000 users)
- Supabase free tier: Sufficient
- Vercel free tier: Sufficient
- Manual customer support: Manageable

### V2 (1000-10,000 users)
- Upgrade Supabase to Pro ($25/month)
- Upgrade Vercel if needed
- Consider Redis for caching
- Hire customer support

### V3 (10,000+ users)
- Dedicated PostgreSQL (AWS RDS or similar)
- CDN for static assets
- Load balancing
- Dedicated infrastructure team

## Technology Decision Log

| Decision | Choice | Alternative Considered | Rationale |
|----------|--------|----------------------|-----------|
| Database | Supabase | Firebase, MongoDB | SQL flexibility, built-in auth, free tier |
| Frontend | React | Vue, Svelte | Ecosystem, hiring pool, Tailwind support |
| Styling | Tailwind | Material-UI, CSS | Speed, customization, file size |
| Payments | Stripe | PayPal, Paddle | Standard, subscriptions, trial support |
| Hosting | Vercel | Netlify, AWS | Ease of use, auto-deploy, free tier |
| Email | Resend | SendGrid, AWS SES | Modern DX, React templates, pricing |
| Extension Type | Manifest V3 | Manifest V2 | Future-proof, required by Chrome |

## Open Technical Questions

1. **Extension Framework**: Vanilla JS vs React for extension?
   - Vanilla JS: Lighter, faster
   - React: Reusable components, familiar
   - **Recommendation**: Start with Vanilla JS for V1

2. **Real-time Updates**: WebSockets vs Polling?
   - Supabase has real-time built-in
   - **Recommendation**: Use Supabase real-time subscriptions

3. **Data Retention**: How long to store conversations?
   - **Recommendation**: 90 days default, allow parent to configure

4. **Extension Permissions**: What minimum permissions needed?
   - **Recommendation**: Only specific AI domains, not all websites