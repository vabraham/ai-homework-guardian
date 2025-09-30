# Technical Architecture - ThinkFirst

## Overview
ThinkFirst is a Chrome extension and web dashboard that helps knowledge workers maintain cognitive fitness while using AI tools. This document outlines the technical architecture for Version 1 (professional tool) as defined in our product strategy.

---

## Platform Approach Decision

### Why Browser Extension (Not Web App or Desktop App)

This was a critical architectural decision that required analysis of three primary approaches:

#### Option 1: Browser Extension ⭐ **CHOSEN FOR MVP**

**Pros:**
- ✅ **Direct DOM access**: Can track prompt iterations, edits, copy-paste behavior in real-time
- ✅ **Passive monitoring**: Runs automatically when user visits AI platforms
- ✅ **Low installation friction**: Install once, works everywhere across tabs
- ✅ **Platform coverage**: All major AI tools are web-based (ChatGPT, Claude, Gemini, Perplexity)
- ✅ **Distribution**: Chrome Web Store provides discovery and automatic updates
- ✅ **Cross-session tracking**: Can correlate behavior across multiple AI platforms in one session

**Cons:**
- ❌ **Brittle**: AI platforms change UI frequently (DOM selectors break)
- ❌ **Limited to browser**: Can't track IDE extensions (Copilot, Cursor) or native apps
- ❌ **Extension fatigue**: Users already have many extensions
- ❌ **Review process**: Chrome Web Store approval takes 2-4 weeks
- ❌ **Mobile gap**: Doesn't work on mobile browsers

#### Option 2: Web App (Screen Sharing/Manual Entry)

**Pros:**
- ✅ Platform independent
- ✅ No installation friction
- ✅ Mobile friendly
- ✅ Easier to iterate (no store approval)

**Cons:**
- ❌ **Can't track engagement quality automatically**: No way to detect prompt iterations, output modifications, verification behaviors
- ❌ **Requires manual input**: Users must self-report interactions
- ❌ **Low engagement**: Users forget to log
- ❌ **Privacy concerns**: Screen recording raises red flags
- ❌ **Core value prop broken**: Can't passively measure research-backed metrics

#### Option 3: Desktop App (System-Level Monitoring)

**Pros:**
- ✅ Comprehensive coverage (browser + IDE + native apps)
- ✅ More powerful system-level APIs
- ✅ Can detect tab switches, clipboard usage

**Cons:**
- ❌ **Massive friction**: Download, install, grant system permissions
- ❌ **Platform-specific builds**: Separate apps for Windows, Mac, Linux (3x dev effort)
- ❌ **Distribution challenge**: No app store presence initially
- ❌ **Privacy nightmare**: System-level access feels like keylogger
- ❌ **Lower conversion**: Much harder to get users to download desktop app vs install extension

### Decision: Browser Extension + Web Dashboard Hybrid

**MVP Architecture:**
1. **Browser Extension**: Tracks engagement quality metrics on AI platforms
2. **Web Dashboard**: Rich analytics, AI Mastery Score, coaching insights (mobile-friendly)

**Rationale:**
- Core value prop (tracking prompt iterations, output modifications, verification) **requires DOM access**
- All target AI platforms are currently web-based
- Lowest friction for validation phase (beta users will install extension, won't download desktop app)
- Can expand to desktop companion app in V2 if validated demand exists

### Mitigation Strategies for "Brittleness" Concern

The biggest risk with browser extensions is AI platforms changing their UI, breaking our DOM selectors. This is a **solvable engineering problem**, not a deal-breaker.

**Technical Mitigations:**

1. **Multi-Selector Strategy**:
   ```javascript
   // Test 3-5 different selectors for each element
   const PROMPT_INPUT_SELECTORS = [
     'textarea[data-id="root"]',           // Primary
     '#prompt-textarea',                    // Fallback 1
     'textarea[placeholder*="message"]',    // Fallback 2
     'form textarea:first-of-type',         // Fallback 3
     '[contenteditable="true"]'             // Last resort
   ];
   ```

2. **Automated Platform Testing**:
   - Daily automated tests against live AI platforms (Playwright/Puppeteer)
   - Alert system when selectors fail
   - < 24hr turnaround for fixes

3. **User Reporting**:
   - "Is ThinkFirst working correctly?" button in extension
   - Automatic error reporting to Sentry
   - User feedback loop for platform changes

4. **Resilient Design**:
   - Graceful degradation: if one metric fails, others continue working
   - Platform-specific modules: isolate breaking changes to one platform
   - Version-specific selectors: detect platform version and adapt

5. **Community Monitoring**:
   - Monitor AI platform changelog/release notes
   - Beta testing with early adopters
   - Canary deployments (10% of users get updates first)

**Budget Allocation:**
- 20% of ongoing development time for maintenance and platform updates
- This is the **competitive moat**: once solved, hard for others to replicate

**V2 Expansion Options** (only if validated demand):
- Safari/Firefox extensions (broader browser coverage)
- Desktop companion app for IDE AI assistants (Copilot, Cursor)
- Mobile PWA for on-the-go insights (read-only dashboard)

---

## Core Architecture Components

### 1. Browser Extension (Manifest V3)
**Purpose**: Monitor AI tool interactions and provide passive insights

**Key Features**:
- Content script injection for AI platforms (ChatGPT, Claude, Gemini, Perplexity)
- MutationObserver for DOM monitoring
- Background service worker for data processing
- Local pattern detection for privacy
- Minimal permissions (specific domains only)

### 2. Pattern Detection Engine
**Purpose**: Identify AI engagement quality and mastery indicators

**V1 Approach**: Client-side analysis (Research-Backed Metrics)
- **Prompt iteration tracking**: Count refinements within session (critical thinking - Microsoft research)
- **Output modification detection**: Track copy-paste vs modification (ownership - MIT research)
- **Verification behavior**: Detect switching to other sources/tabs (metacognition - Microsoft research)
- **Reflection time**: Time before first prompt and between iterations (thinking indicator)
- **Session grouping**: Identify related interactions for context
- Local processing for privacy

**V2+ Enhancement**: Server-side ML models for deeper insights
- Prompt quality scoring using NLP
- Pattern recognition across users (anonymized benchmarking)
- Personalized coaching recommendations

### 3. Web Dashboard
**Purpose**: Display AI Mastery insights and engagement quality metrics

**Technology Stack**:
- React + Tailwind CSS for rapid development
- Responsive design for all devices
- Real-time data updates via Supabase subscriptions
- Interactive charts for pattern visualization

### 4. Backend Infrastructure
**Purpose**: Data storage, authentication, and processing

**Primary Choice**: Supabase
- PostgreSQL for flexible data modeling
- Row-Level Security for privacy
- Real-time subscriptions for live updates
- Built-in authentication
- Generous free tier for bootstrapping

### 5. Payment Processing
**Purpose**: Subscription management

**Solution**: Stripe
- Subscription billing ($25/month)
- Free trial management
- Customer portal for self-service
- Webhook integration for status updates

---

## Technology Stack

### Frontend Technologies

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Extension | Vanilla JavaScript | Lighter weight, faster performance, no build step |
| Dashboard | React 18 | Component reusability, rich ecosystem, hooks |
| Styling | Tailwind CSS | Rapid prototyping, consistent design, responsive by default |
| State Management | Zustand or Context API | Simple state for V1, can scale as needed |
| Charts | Recharts or Chart.js | Visualize cognitive patterns and trends |
| Bundler | Vite | Fast development, optimized production builds |

### Backend Technologies

| Component | Technology | Rationale |
|-----------|-----------|-----------|
| Database | Supabase (PostgreSQL) | SQL flexibility, built-in auth, real-time, generous free tier |
| Authentication | Supabase Auth | Integrated with database, supports magic links |
| File Storage | Supabase Storage | For future export features |
| Email Service | Resend | Modern DX, React Email templates, good deliverability |
| Hosting | Vercel | Automatic deployments, edge functions, free tier |
| Analytics | PostHog or Plausible | Privacy-focused, detailed insights |

---

## Database Schema (PostgreSQL)

```sql
-- Users table (professionals using ThinkFirst)
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  name TEXT,
  created_at TIMESTAMP DEFAULT NOW(),
  subscription_status TEXT DEFAULT 'trial',
  subscription_id TEXT, -- Stripe subscription ID
  trial_ends_at TIMESTAMP DEFAULT NOW() + INTERVAL '7 days',
  settings JSONB DEFAULT '{
    "insights_enabled": true,
    "weekly_digest": true,
    "reflection_prompts": false
  }'::jsonb
);

-- AI Interactions table (Engagement Quality Metrics)
CREATE TABLE ai_interactions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  platform TEXT NOT NULL, -- 'chatgpt', 'claude', 'gemini', 'perplexity'

  -- Engagement Quality Metrics (Research-Backed)
  prompt_iteration_count INTEGER DEFAULT 1, -- How many times prompt was refined (critical thinking indicator)
  output_modification_rate NUMERIC(3,2), -- % of AI output modified (ownership indicator - MIT metric)
  verification_behavior BOOLEAN DEFAULT false, -- Did user verify with other sources (metacognition - Microsoft)
  time_to_first_prompt INTEGER, -- Seconds thinking before first query (reflection indicator)
  time_between_iterations INTEGER, -- Average time between prompt refinements

  -- Legacy/Context
  query_hash TEXT, -- Hashed for privacy, not stored in plaintext
  interaction_type TEXT, -- 'debugging', 'writing', 'research', 'problem_solving'
  session_id UUID, -- Group related interactions
  timestamp TIMESTAMP DEFAULT NOW(),
  metadata JSONB -- Additional context, verification sources, etc.
);

-- Cognitive Patterns table (AI Mastery Tracking)
CREATE TABLE cognitive_patterns (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  date DATE NOT NULL,

  -- AI Mastery Score Components (Research-Based)
  ai_mastery_score INTEGER, -- Overall AI Mastery Score (0-100)
  avg_prompt_iterations NUMERIC(4,2), -- Average iterations per session
  avg_output_modification NUMERIC(3,2), -- Average modification rate
  verification_frequency NUMERIC(3,2), -- % of interactions with verification
  reflection_time_avg INTEGER, -- Average time thinking before prompting

  -- Qualitative Patterns
  pattern_type TEXT, -- 'mastery_building', 'passive_consumption', 'improving', 'regressing'
  insights JSONB, -- Daily insights: celebration messages, concerns, recommendations
  created_at TIMESTAMP DEFAULT NOW(),

  UNIQUE(user_id, date) -- One record per user per day
);

-- Achievements table (AI Mastery Gamification)
CREATE TABLE achievements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  achievement_type TEXT NOT NULL, -- 'prompt_master', 'verification_champion', 'iteration_expert', 'mastery_streak', etc.
  achieved_at TIMESTAMP DEFAULT NOW(),
  metadata JSONB -- Details: streak length, score achieved, specific accomplishment
);

-- Team Features (V2)
CREATE TABLE teams (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMP DEFAULT NOW(),
  settings JSONB
);

CREATE TABLE team_members (
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  role TEXT DEFAULT 'member', -- 'admin', 'member'
  joined_at TIMESTAMP DEFAULT NOW(),
  PRIMARY KEY (team_id, user_id)
);
```

---

## Privacy & Security Architecture

### Privacy-First Design Principles
Based on the concern that 41% of AI Chrome extensions collect PII, we must be in the other 59%.

**Data Minimization**:
- Hash queries locally before transmission
- Store patterns, not content
- No storage of actual AI conversation content
- Metadata only: timestamps, duration, categories

**Local Processing**:
- Pattern detection runs client-side when possible
- Aggregate data before sending to server
- Option for fully local mode (no cloud sync)

**User Control**:
- Clear opt-in/opt-out for all features
- One-click data export
- One-click complete deletion
- Transparent data usage

### Security Measures

**Encryption**:
- TLS 1.3 for all data in transit
- AES-256 for sensitive data at rest
- End-to-end encryption for team features (V2)

**Authentication**:
- Supabase Auth with JWT tokens
- Session management with refresh tokens
- Optional 2FA (V2)

**Extension Security**:
- Content Security Policy (CSP) headers
- Minimal permissions (specific domains only)
- No eval() or innerHTML usage
- Regular security audits

---

## Extension Architecture

### Content Script Strategy

```javascript
// Platform-specific selectors (maintained separately for easy updates)
const PLATFORM_CONFIG = {
  chatgpt: {
    domain: 'chat.openai.com',
    selectors: {
      input: '[data-testid="composer-input"]',
      messages: '.message-content',
      thinkingIndicator: '.typing-indicator'
    }
  },
  claude: {
    domain: 'claude.ai',
    selectors: {
      input: '[contenteditable="true"]',
      messages: '[data-testid="message"]',
      thinkingIndicator: '.loading-state'
    }
  },
  // ... other platforms
};
```

### Message Flow Architecture

1. **Content Script** → Captures user interactions
2. **Background Service Worker** → Processes and analyzes patterns
3. **Local Storage** → Temporary queue for offline resilience
4. **Supabase API** → Stores aggregated insights
5. **Dashboard** → Displays insights via real-time subscriptions

### Performance Optimization

**Extension Performance Targets**:
- CPU usage: <1% when idle
- Memory: <30MB RAM
- No impact on AI platform performance
- Debounced DOM observations (100ms)

**Dashboard Performance Targets**:
- Initial load: <1.5 seconds
- Time to interactive: <2.5 seconds
- Lighthouse score: >95
- Core Web Vitals: All green

---

## Development Environment

### Required Tools
```bash
# Prerequisites
node >= 18.0.0
npm >= 9.0.0
git >= 2.30.0

# Development tools
- VS Code with extensions:
  - ESLint
  - Prettier
  - Tailwind CSS IntelliSense
  - Chrome Extension Debugger
```

### Project Structure
```
thinkfirst/
├── extension/                 # Chrome extension
│   ├── manifest.json         # Manifest V3 configuration
│   ├── content-scripts/      # Platform-specific scripts
│   ├── background/           # Service worker
│   ├── lib/                 # Shared utilities
│   └── assets/              # Icons, images
├── dashboard/                # React dashboard
│   ├── src/
│   │   ├── components/      # Reusable components
│   │   ├── pages/          # Route pages
│   │   ├── hooks/          # Custom React hooks
│   │   ├── utils/          # Helper functions
│   │   └── styles/         # Tailwind configs
│   ├── public/
│   └── package.json
├── shared/                  # Shared types/constants
├── docs/                   # Documentation
└── scripts/                # Build/deployment scripts
```

---

## Deployment Strategy

### Extension Deployment
1. **Development**: Load unpacked for testing
2. **Beta**: Distribute .crx file to beta testers
3. **Production**: Chrome Web Store (one-time $5 fee)
4. **Updates**: Automatic via Chrome Web Store

### Dashboard Deployment
1. **Staging**: Vercel preview deployments on PR
2. **Production**: Automatic deployment on main branch merge
3. **Rollback**: One-click via Vercel dashboard
4. **CDN**: Automatic edge caching via Vercel

### Database Migrations
1. **Development**: Supabase migrations locally
2. **Staging**: Apply to staging project first
3. **Production**: Blue-green deployment pattern
4. **Rollback**: Migration down scripts ready

---

## Monitoring & Observability

### Application Monitoring
- **Sentry**: Error tracking and performance monitoring
- **LogRocket**: Session replay for debugging (optional)
- **Custom metrics**: Cognitive pattern detection accuracy

### Infrastructure Monitoring
- **Vercel Analytics**: Web vitals and performance
- **Supabase Dashboard**: Database performance and queries
- **Stripe Dashboard**: Payment and subscription metrics

### Key Metrics to Track
- Extension install/uninstall rate
- Daily active users (DAU)
- Interaction capture rate
- Pattern detection accuracy
- Dashboard load times
- API response times
- Error rates by feature

---

## API Design

### RESTful Endpoints (Supabase auto-generates)
```
GET    /api/interactions     # Get user's AI interactions
POST   /api/interactions     # Record new interaction
GET    /api/patterns        # Get cognitive patterns
GET    /api/insights        # Get daily/weekly insights
GET    /api/achievements    # Get user achievements
PATCH  /api/settings        # Update user settings
```

### Real-time Subscriptions
```javascript
// Subscribe to new insights
supabase
  .channel('insights')
  .on('postgres_changes', {
    event: 'INSERT',
    schema: 'public',
    table: 'cognitive_patterns',
    filter: `user_id=eq.${userId}`
  }, handleNewInsight)
  .subscribe()
```

---

## Scalability Considerations

### V1 (0-1,000 users)
- Supabase free tier: Sufficient for 50,000 MAU
- Vercel free tier: 100GB bandwidth
- Manual customer support: Manageable

### V2 (1,000-10,000 users)
- Supabase Pro: $25/month
- Vercel Pro: $20/month
- Consider Redis for caching
- Automated support with Intercom

### V3 (10,000+ users)
- Dedicated PostgreSQL instance
- Multiple Vercel projects for isolation
- CloudFlare for global CDN
- Dedicated infrastructure team

---

## Technical Decisions Log

| Decision | Choice | Alternative | Rationale |
|----------|--------|------------|-----------|
| Extension Framework | Vanilla JS | React/Vue | Lighter, faster, simpler for V1 |
| Database | PostgreSQL (Supabase) | MongoDB, Firebase | SQL flexibility, better for analytics |
| Pattern Detection | Client-side | Server-side | Privacy, lower costs, faster |
| Dashboard Framework | React | Next.js | Simpler for SPA, no SSR needed yet |
| State Management | Context/Zustand | Redux | Simpler for current needs |
| Payment Provider | Stripe | Paddle, Lemon Squeezy | Industry standard, best docs |
| Email Service | Resend | SendGrid, AWS SES | Modern DX, good for SaaS |
| Monitoring | Sentry | Rollbar, Bugsnag | Best free tier, great integrations |

---

## Compliance & Certifications

### Required for Launch
- [ ] Privacy Policy (GDPR/CCPA compliant)
- [ ] Terms of Service
- [ ] Cookie Policy
- [ ] Chrome Web Store policies compliance

### Required by Month 6 (Enterprise)
- [ ] SOC2 Type II certification
- [ ] GDPR compliance documentation
- [ ] CCPA compliance
- [ ] ISO 27001 (optional but valuable)

---

## Development Workflow

### Git Workflow
- Main branch: Production
- Develop branch: Staging
- Feature branches: feature/[name]
- Hotfix branches: hotfix/[issue]

### Code Quality Standards
- ESLint + Prettier for consistency
- Husky for pre-commit hooks
- 80% test coverage goal (V2)
- Code reviews required for main

### CI/CD Pipeline
```yaml
# GitHub Actions workflow
- Lint and format check
- Run tests (when added)
- Build extension
- Build dashboard
- Deploy to Vercel (dashboard)
- Upload to Chrome Web Store (manual for now)
```

---

## Risk Mitigation

### Technical Risks

**AI Platform Changes**:
- Maintain multiple selector strategies
- Daily automated testing
- Quick response team for fixes
- Fallback detection methods

**Extension Rejection**:
- Minimal permissions
- Clear privacy disclosure
- No remote code execution
- Regular policy review

**Performance Issues**:
- Lazy loading
- Code splitting
- Debounced operations
- Performance budgets

### Data Risks

**Data Loss**:
- Daily automated backups
- Point-in-time recovery
- Multi-region replication (V2)

**Data Breach**:
- Minimal data collection
- Encryption everywhere
- Regular security audits
- Bug bounty program (V2)

---

## Future Technical Roadmap

### V2 Technical Enhancements (Months 2-3)
- Advanced ML pattern detection
- Team collaboration features
- API for integrations
- Mobile companion app (React Native)
- Offline mode with sync

### V3 Platform Evolution (Months 4-6)
- Multi-browser support (Firefox, Safari, Edge)
- Enterprise SSO (SAML, OAuth)
- Advanced analytics dashboard
- White-label capabilities
- Public API

### Long-term Vision (Year 2)
- AI coaching engine
- Predictive insights
- Cross-platform desktop app
- Integration marketplace
- Open-source components

---

## Cost Analysis

### Monthly Infrastructure Costs

**V1 (0-1,000 users)**: ~$50/month
- Supabase: Free tier
- Vercel: Free tier
- Resend: $20/month
- Domain/SSL: $10/month
- Monitoring: Free tiers

**V2 (1,000-10,000 users)**: ~$200/month
- Supabase Pro: $25/month
- Vercel Pro: $20/month
- Resend: $50/month
- Monitoring: $50/month
- CDN/Cache: $50/month

**V3 (10,000+ users)**: ~$2,000/month
- Database: $500/month
- Hosting: $300/month
- Email: $200/month
- CDN: $500/month
- Monitoring: $500/month

---

## Conclusion

This technical architecture is designed to support ThinkFirst's mission of helping knowledge workers maintain cognitive fitness while using AI. The architecture prioritizes:

1. **Privacy**: Local processing, minimal data collection
2. **Performance**: Fast, lightweight, non-intrusive
3. **Scalability**: Can grow from 0 to 100,000+ users
4. **Security**: Industry best practices throughout
5. **Flexibility**: Easy to iterate based on user feedback

The chosen stack enables rapid development while maintaining professional standards, perfect for a bootstrapped product that can scale into enterprise.