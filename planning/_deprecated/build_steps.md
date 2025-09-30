---
## ⚠️ DEPRECATED DOCUMENT
**Status:** This document is deprecated as of September 30, 2025.
**Reason:** These build steps were for the original parental monitoring concept. The new "ThinkFirst" product for professionals requires different implementation priorities.
**Current Build Plan:** See `/planning/action_plan.md` for updated build steps focused on cognitive fitness tracking for professionals.
**Note:** Core technical approaches (Chrome extension, dashboard) remain valid but UI/UX and features need complete redesign.
---

# AI Homework Guardian - Build Steps

## 2-Week Development Timeline

## Pre-Build (Week -1): Validation

### Day -7 to -1: Market Validation
- [ ] Create landing page (Carrd or Webflow)
- [ ] Write compelling copy: "Is your child using AI to cheat?"
- [ ] Add email capture form (Mailchimp/ConvertKit)
- [ ] Set up Facebook Ads ($100 budget)
- [ ] Set up Google Ads ($100 budget)
- [ ] Post in parenting subreddits (r/Parenting, r/Teachers)
- [ ] **Success Metric**: 100+ waitlist signups
- [ ] Survey signups: "What's your biggest concern about kids + AI?"

### Day -1: Pre-Development Setup
- [ ] Purchase domain (aiHomeworkGuardian.com or similar)
- [ ] Create GitHub repository (private initially)
- [ ] Set up Supabase project
- [ ] Create Stripe account (test mode)
- [ ] Set up Vercel account
- [ ] Install development tools (Node, Git, VS Code extensions)

---

## Week 1: Core Extension + Backend

### Day 1: Chrome Extension Foundation
**Goal**: Get basic extension running and capturing ChatGPT conversations

**Tasks**:
- [ ] Create extension folder structure
- [ ] Write manifest.json (Manifest V3)
- [ ] Create content script for ChatGPT
- [ ] Implement DOM observer to detect new messages
- [ ] Extract prompt and response from ChatGPT UI
- [ ] Log conversations to console (test)
- [ ] Load unpacked extension in Chrome and test

**Deliverable**: Extension that logs ChatGPT conversations to console

**Code Checkpoint**:
```javascript
// Test: Visit ChatGPT, have conversation, see logs in console
console.log('Captured:', { prompt: '...', response: '...' });
```

---

### Day 2: Multi-Platform Support
**Goal**: Extend monitoring to Claude, Gemini, Perplexity

**Tasks**:
- [ ] Study DOM structure of Claude.ai
- [ ] Create content script for Claude
- [ ] Study DOM structure of Gemini
- [ ] Create content script for Gemini  
- [ ] Study DOM structure of Perplexity
- [ ] Create content script for Perplexity
- [ ] Abstract common monitoring logic
- [ ] Test all platforms

**Deliverable**: Extension monitors all 4 AI platforms

**Platform-Specific Selectors**:
```javascript
const PLATFORM_CONFIG = {
  chatgpt: { 
    userInput: '.user-message',
    aiResponse: '.assistant-message' 
  },
  claude: { 
    userInput: '[data-testid="user-message"]',
    aiResponse: '[data-testid="assistant-message"]' 
  },
  // etc.
};
```

---

### Day 3: Background Service Worker
**Goal**: Process and prepare data for sending to backend

**Tasks**:
- [ ] Create background service worker
- [ ] Set up message passing (content script → background)
- [ ] Implement cheating detection algorithm (keyword scoring)
- [ ] Add timestamp and metadata to conversations
- [ ] Test scoring algorithm with sample prompts
- [ ] Log scored data to console

**Deliverable**: Background worker scores conversations

**Test Cases**:
```javascript
// Should score HIGH (cheating)
"Write my essay about climate change" → ~70-80 score

// Should score LOW (learning)  
"Can you explain what climate change means?" → ~10-20 score
```

---

### Day 4: Supabase Setup
**Goal**: Database ready to receive data

**Tasks**:
- [ ] Create Supabase tables (users, children, conversations, alerts)
- [ ] Set up Row Level Security (RLS) policies
- [ ] Create API keys (anon and service role)
- [ ] Test database connection from Node
- [ ] Write helper functions (insertConversation, etc.)
- [ ] Create seed data for testing
- [ ] Test CRUD operations

**Deliverable**: Working Supabase database with test data

**SQL to Run**:
```sql
-- Copy schema from TECH_STACK.md
-- Enable RLS on all tables
-- Create policies for parent/child access
```

---

### Day 5: Extension → Supabase Integration
**Goal**: Extension sends data to database

**Tasks**:
- [ ] Install Supabase JS client in extension
- [ ] Configure API keys in extension
- [ ] Send conversation data to Supabase from background worker
- [ ] Handle errors (offline, rate limits)
- [ ] Add retry logic
- [ ] Test end-to-end: ChatGPT → Extension → Supabase
- [ ] Verify data appears in Supabase dashboard

**Deliverable**: Extension successfully saves conversations to database

**Test**:
1. Have conversation on ChatGPT
2. Check Supabase dashboard
3. See new row in `conversations` table

---

### Day 6: Authentication & Linking
**Goal**: Parent can link extension to their account

**Tasks**:
- [ ] Implement extension linking code generation
- [ ] Create storage for linking code in extension
- [ ] Build background task to register with Supabase
- [ ] Test linking flow (generate code → enter on dashboard → linked)
- [ ] Add error handling (invalid code, expired code)
- [ ] Store child_id in extension local storage

**Deliverable**: Extension can be linked to parent account

**Flow**:
1. Extension generates unique code (e.g., "AHHG-1234-5678")
2. Shows code in popup/console
3. Parent enters code on dashboard
4. Extension validates and stores child_id

---

### Day 7: Pattern Detection & Alerts
**Goal**: Automatic flagging of suspicious conversations

**Tasks**:
- [ ] Refine scoring algorithm based on test cases
- [ ] Add thresholds (score >60 = flag)
- [ ] Create alerts when conversations flagged
- [ ] Insert alerts into database
- [ ] Add flag_reason text ("Detected homework assistance request")
- [ ] Test with various prompts
- [ ] Tune scoring weights

**Deliverable**: Flagged conversations create alerts

**Edge Cases to Test**:
- False positives (learning prompts flagged)
- False negatives (sneaky cheating not flagged)
- Mixed prompts ("Explain X then write my essay about it")

---

## Week 2: Dashboard + Polish

### Day 8: Dashboard Scaffold
**Goal**: Basic React dashboard with auth

**Tasks**:
- [ ] Create React app with Vite
- [ ] Install Tailwind CSS
- [ ] Set up Supabase client
- [ ] Create login/signup pages
- [ ] Implement Supabase auth
- [ ] Create protected routes
- [ ] Build basic layout (header, sidebar, main)
- [ ] Deploy to Vercel (connect Git repo)

**Deliverable**: Working dashboard with login

**Pages Needed**:
- `/login` - Login page
- `/signup` - Sign up page  
- `/dashboard` - Main dashboard (protected)

---

### Day 9: Conversations View
**Goal**: Display captured conversations

**Tasks**:
- [ ] Fetch conversations from Supabase
- [ ] Create timeline view component
- [ ] Show prompt + response for each conversation
- [ ] Add platform badges (ChatGPT, Claude, etc.)
- [ ] Implement filtering (by date, platform, flagged)
- [ ] Add conversation detail modal
- [ ] Style with Tailwind (cards, colors, spacing)

**Deliverable**: Parent can see all conversations

**UI Elements**:
- Timeline with timestamps
- Expandable conversation cards
- Platform icons
- Flag indicators (red badge for flagged)

---

### Day 10: Alerts & Notifications
**Goal**: Alert system for flagged conversations

**Tasks**:
- [ ] Create alerts page/section
- [ ] Fetch unviewed alerts from Supabase
- [ ] Show alert count badge
- [ ] Mark alerts as viewed when clicked
- [ ] Add alert detail view
- [ ] Show context (full conversation + why flagged)
- [ ] Style alerts (danger colors, clear CTAs)

**Deliverable**: Alerts page shows flagged conversations

**Alert Card**:
```
⚠️ Suspicious Activity Detected
Johnny asked ChatGPT to "write my essay about..."
2 hours ago | View Conversation →
```

---

### Day 11: Email Integration
**Goal**: Parents receive email alerts

**Tasks**:
- [ ] Set up Resend account
- [ ] Create email templates (React Email)
- [ ] Implement alert email sending
- [ ] Create welcome email template
- [ ] Implement weekly digest email
- [ ] Set up email preferences in dashboard
- [ ] Test emails (use mailtrap.io for testing)
- [ ] Schedule weekly digest (cron job or Supabase function)

**Deliverable**: Parents receive email alerts

**Email Types**:
1. Welcome email (on signup)
2. Instant alerts (when flagged conversation detected)
3. Weekly digest (every Sunday)

---

### Day 12: Stripe Integration
**Goal**: Payment and subscription management

**Tasks**:
- [ ] Set up Stripe products (monthly, annual)
- [ ] Create Stripe Checkout session
- [ ] Build pricing page on dashboard
- [ ] Implement trial logic (7 days)
- [ ] Create Stripe Customer Portal link
- [ ] Set up webhooks (subscription events)
- [ ] Update user subscription_status in Supabase
- [ ] Add payment wall (block access after trial)

**Deliverable**: Complete payment flow

**Test Flow**:
1. User signs up → 7-day trial starts
2. Trial ends → prompt to subscribe
3. User pays → full access granted
4. User can manage subscription in portal

---

### Day 13: Polish & UX
**Goal**: Smooth user experience

**Tasks**:
- [ ] Create onboarding flow (after signup)
- [ ] Add empty states ("No conversations yet")
- [ ] Improve loading states (skeletons, spinners)
- [ ] Add error messages (user-friendly)
- [ ] Implement responsive design (mobile)
- [ ] Add tooltips and help text
- [ ] Create FAQ section
- [ ] Test all flows as parent and child

**Deliverable**: Polished, intuitive interface

**Key UX Improvements**:
- Clear instructions for extension setup
- Visual feedback for all actions
- Helpful error messages
- Smooth animations/transitions

---

### Day 14: Testing & Deploy
**Goal**: Bug-free, production-ready app

**Tasks**:
- [ ] Full end-to-end testing
  - [ ] Sign up → Install extension → Link → See conversations
  - [ ] Test all 4 AI platforms
  - [ ] Test flagging logic
  - [ ] Test alerts and emails
  - [ ] Test payment flow
- [ ] Fix critical bugs
- [ ] Optimize performance (Lighthouse audit)
- [ ] Add analytics (Plausible)
- [ ] Write README.md
- [ ] Package extension for Chrome Web Store
- [ ] Submit to Chrome Web Store
- [ ] Final Vercel deployment

**Deliverable**: Live product ready for beta users

**Pre-Launch Checklist**:
- [ ] All critical features working
- [ ] No console errors
- [ ] Privacy policy posted
- [ ] Terms of service posted
- [ ] Support email set up
- [ ] Stripe in live mode
- [ ] Domain SSL active

---

## Week 3: Beta & Launch

### Beta Testing (Days 15-21)
- [ ] Email waitlist: "We're live! Here's your early access"
- [ ] Onboard 10-20 beta users
- [ ] Collect feedback daily
- [ ] Fix bugs and iterate
- [ ] Monitor Sentry for errors
- [ ] Track key metrics (signups, conversions, churn)

### Launch Prep
- [ ] Create launch assets (screenshots, demo video)
- [ ] Write Product Hunt description
- [ ] Prepare social media posts
- [ ] Set up customer support system (Intercom/email)
- [ ] Create content (blog post: "Why we built this")

### Launch Day (Day 22)
- [ ] Post on Product Hunt (aim for 9am PST)
- [ ] Share in parenting subreddits
- [ ] Post in education Facebook groups
- [ ] Send email to waitlist
- [ ] Monitor for issues and respond quickly
- [ ] Engage with Product Hunt comments
- [ ] Track signups and conversions

### Post-Launch (Days 23-30)
- [ ] Daily bug fixes and improvements
- [ ] Respond to all user feedback within 24 hours
- [ ] Weekly user interviews (5-10 parents)
- [ ] Iterate based on feedback
- [ ] Write case studies from successful users
- [ ] Plan V2 features based on requests

---

## Technical Milestones

### Milestone 1: Extension Works (End of Day 5)
**Criteria**:
- ✅ Extension monitors all 4 AI platforms
- ✅ Data successfully saves to Supabase
- ✅ Scoring algorithm detects cheating patterns
- ✅ No major bugs in data capture

### Milestone 2: Dashboard Functional (End of Day 11)
**Criteria**:
- ✅ Parents can login and view conversations
- ✅ Alerts display flagged conversations
- ✅ Email notifications working
- ✅ Mobile responsive

### Milestone 3: Full Product (End of Day 14)
**Criteria**:
- ✅ Payment flow complete
- ✅ Extension available in Chrome Web Store
- ✅ All features working end-to-end
- ✅ Ready for beta users

---

## Daily Standup Questions

Ask yourself at the start of each day:
1. **What did I complete yesterday?**
2. **What am I building today?**
3. **What blockers do I have?**
4. **Am I on track for the 2-week deadline?**

---

## Common Blockers & Solutions

### Blocker: Can't capture AI responses correctly
**Solution**: 
- Use MutationObserver instead of polling
- Inspect DOM carefully for each platform
- Look for consistent selectors (data-testid, aria-labels)

### Blocker: Extension not saving to Supabase
**Solution**:
- Check CORS settings in Supabase
- Verify API keys are correct
- Check browser console for errors
- Test API calls in Postman first

### Blocker: Scoring algorithm too many false positives
**Solution**:
- Lower thresholds (>70 instead of >60)
- Add more learning keywords to reduce score
- Test with real homework scenarios
- Get feedback from beta parents

### Blocker: Dashboard performance slow
**Solution**:
- Add pagination (only load recent conversations)
- Use React.memo for expensive components
- Optimize Supabase queries (add indexes)
- Lazy load conversation details

### Blocker: Chrome Web Store rejection
**Common reasons**:
- Privacy policy missing → Add to website
- Permissions too broad → Request minimum needed
- Description unclear → Clarify extension purpose
- Screenshots missing → Add clear screenshots

---

## Code Quality Checklist

Before committing code each day:
- [ ] No console.log statements (use proper logging)
- [ ] Error handling for all async operations
- [ ] TypeScript types defined (if using TS)
- [ ] Comments for complex logic
- [ ] Remove unused imports
- [ ] Format with Prettier
- [ ] Git commit with clear message

---

## Testing Checklist

### Extension Testing
- [ ] Works on all 4 AI platforms
- [ ] Captures complete conversations (not cut off)
- [ ] Handles rapid-fire messages
- [ ] Works when user scrolls up/down chat
- [ ] Doesn't break AI platform functionality
- [ ] Minimal performance impact
- [ ] Works in incognito mode
- [ ] Persists after browser restart

### Dashboard Testing
- [ ] Login/logout works
- [ ] All pages load without errors
- [ ] Data refreshes correctly
- [ ] Filters work (date, platform, flagged)
- [ ] Mobile responsive (test on real device)
- [ ] Email notifications arrive
- [ ] Payment flow completes
- [ ] Works in Chrome, Safari, Firefox

### Edge Cases
- [ ] No internet connection (extension)
- [ ] Supabase down (graceful errors)
- [ ] Very long conversations (>10k chars)
- [ ] Multiple AI tabs open simultaneously
- [ ] User clears browser data
- [ ] Trial expires exactly at midnight
- [ ] Stripe webhook failures

---

## Performance Targets

### Extension
- **CPU Usage**: <2% when idle
- **Memory**: <50MB RAM
- **Network**: <1MB data per hour
- **Battery Impact**: Minimal (no constant polling)

### Dashboard
- **Page Load**: <2 seconds (initial)
- **Time to Interactive**: <3 seconds
- **Lighthouse Score**: >90
- **Bundle Size**: <500KB (gzipped)

### Database
- **Query Time**: <200ms (95th percentile)
- **Conversations**: Support 100k+ rows
- **Concurrent Users**: Handle 100+ simultaneous

---

## Security Checklist

- [ ] All API keys in environment variables
- [ ] No sensitive data in Git history
- [ ] Supabase RLS policies enabled
- [ ] HTTPS only (no HTTP)
- [ ] Input sanitization (prevent XSS)
- [ ] SQL injection prevention (Supabase handles this)
- [ ] Rate limiting on API endpoints
- [ ] Secure password requirements
- [ ] Two-factor auth (V2)

---

## Launch Day Checklist

### Technical
- [ ] All services in production mode (Stripe, Supabase)
- [ ] Environment variables set on Vercel
- [ ] Domain DNS propagated
- [ ] SSL certificate active
- [ ] Analytics tracking live
- [ ] Error monitoring active (Sentry)
- [ ] Extension approved by Chrome Web Store
- [ ] Backup plan if anything breaks

### Marketing
- [ ] Landing page updated with "Get Started" CTA
- [ ] Product Hunt post scheduled
- [ ] Social media posts ready
- [ ] Email to waitlist drafted
- [ ] Demo video uploaded to YouTube
- [ ] Screenshots prepared
- [ ] Press kit ready (if reaching out to press)

### Support
- [ ] Support email monitored (support@...)
- [ ] FAQ page live
- [ ] Onboarding guide written
- [ ] Video tutorial recorded
- [ ] Prepared responses for common questions

---

## Post-Launch Metrics to Track

### Week 1
- Daily signups
- Trial → Paid conversion rate
- Daily Active Users (DAU)
- Extension installs
- Conversations captured per user
- Alert accuracy (false positives/negatives)
- Customer support tickets
- Churn rate

### Week 2-4
- Monthly Recurring Revenue (MRR)
- Customer Acquisition Cost (CAC)
- Lifetime Value (LTV)
- Net Promoter Score (NPS)
- Feature usage rates
- Referral rate
- Chrome Web Store rating

### Success Criteria (Month 1)
- **50 paying customers** = $650 MRR
- **<10% churn** = product-market fit signal
- **NPS >40** = users love it
- **4+ star rating** on Chrome Web Store
- **20%+ trial conversion** = pricing validated

---

## When Things Go Wrong

### If Beta Feedback is Negative
- Don't panic, iterate quickly
- Focus on top 3 issues users mention
- Ship fixes within 48 hours
- Over-communicate with beta users
- Consider pivoting if fundamental problem

### If Extension Keeps Breaking
- Simplify: Focus on ChatGPT only first
- Partner with beta users for testing
- Add better error reporting
- Consider alternative capture methods

### If No One Signs Up
- Revisit value proposition
- Lower price temporarily
- Offer extended trial (14 days)
- Do customer development interviews
- Test different marketing channels

### If Chrome Web Store Rejects Extension
- Carefully read rejection reason
- Fix issues and resubmit (1-2 days)
- Have backup: Direct download from website
- Appeal if rejection seems incorrect

---

## Resources & References

### Documentation
- [Chrome Extension Docs](https://developer.chrome.com/docs/extensions/)
- [Supabase Docs](https://supabase.com/docs)
- [Stripe Docs](https://stripe.com/docs)
- [React Docs](https://react.dev)
- [Tailwind CSS](https://tailwindcss.com)

### Code Examples
- Chrome Extension samples: github.com/GoogleChrome/chrome-extensions-samples
- Supabase examples: github.com/supabase/supabase/tree/master/examples

### Communities
- r/webdev - General web development
- r/chrome_extensions - Extension-specific help
- Supabase Discord - Database questions
- Indie Hackers - Product/business advice

---

## Next Steps After V1

### Quick Wins (Week 3-4)
- Add Safari extension support
- Multiple children per account
- Export conversations to PDF
- Dark mode for dashboard
- Browser notifications (in addition to email)

### V2 Features (Month 2-3)
- Mobile apps (iOS/Android)
- Advanced AI detection (use GPT-4 for analysis)
- Usage time limits
- Parent coaching tips
- School/district partnerships
- White-label option

### V3 Vision (Month 6+)
- Social media monitoring
- Gaming/Discord protection
- AI literacy curriculum
- Marketplace for educational content
- API for third-party integrations

---

## Final Pre-Launch Reminders

1. **Ship fast, iterate faster** - V1 doesn't need to be perfect
2. **Talk to users daily** - They'll tell you what to build
3. **Focus on one problem** - Don't add features until core works
4. **Monitor everything** - Logs, errors, metrics, feedback
5. **Stay healthy** - Take breaks, sleep, exercise during build
6. **Have fun** - You're building something that helps families!

**Good luck! 🚀**)
- [ ] Post on Product Hunt (6am PT for max visibility)
- [ ] Share on Twitter/X, LinkedIn
- [ ] Post in relevant subreddits (r/Parenting, r/Teachers)
- [ ] Email launch announcement to waitlist
- [ ] Monitor support channels all day
- [ ] Respond to comments/questions quickly
- [ ] Track metrics: signups, trial starts, conversions

**Success Metrics for Week 3**:
- 100+ signups
- 20+ trial starts
- 5+ paying customers ($65 MRR)
- NPS survey sent to beta users

---

## Contingency Plans

### If Behind Schedule

**Priority Cuts for V1**:
1. **Cut email digests** - Keep instant alerts only
2. **Cut Gemini/Perplexity** - Ship with ChatGPT + Claude only
3. **Cut fancy UI** - Ship with basic but functional design
4. **Cut weekly reports** - Focus on real-time monitoring

**Minimum Viable V1**:
- Extension monitors ChatGPT only
- Dashboard shows conversations
- Alerts for flagged prompts
- Basic Stripe payment
- **Timeline**: Can ship in 10 days if needed

### If Ahead of Schedule

**Nice-to-Have Additions**:
1. Browser notification for alerts
2. Dark mode for dashboard
3. Export conversations to PDF
4. More granular settings (alert thresholds)
5. Mobile-responsive popup UI

---

## Daily Standup Questions

Ask yourself each morning:
1. **What did I accomplish yesterday?**
2. **What am I building today?**
3. **What's blocking me?**
4. **Am I on track for the 2-week deadline?**

## Weekly Review

### End of Week 1 Checklist
- [ ] Extension captures conversations from all 4 platforms
- [ ] Data flows to Supabase successfully
- [ ] Pattern detection working with test cases
- [ ] Linking mechanism functional
- [ ] Can demo: ChatGPT conversation → Supabase dashboard

### End of Week 2 Checklist
- [ ] Dashboard shows all conversations
- [ ] Alerts working (UI + email)
- [ ] Stripe payment flow complete
- [ ] Beta-ready: no critical bugs
- [ ] Chrome Web Store submission ready

---

## Testing Checklist

### Extension Testing
- [ ] **ChatGPT**: Captures prompts and responses correctly
- [ ] **Claude**: Captures prompts and responses correctly
- [ ] **Gemini**: Captures prompts and responses correctly
- [ ] **Perplexity**: Captures prompts and responses correctly
- [ ] **Scoring**: Flags obvious cheating attempts (80%+ accuracy)
- [ ] **Scoring**: Doesn't flag learning prompts (90%+ accuracy)
- [ ] **Offline**: Queues data when offline, syncs when online
- [ ] **Performance**: No noticeable lag on AI websites
- [ ] **Privacy**: No data leaks to console in production mode

### Dashboard Testing
- [ ] **Auth**: Signup, login, logout work smoothly
- [ ] **Conversations**: All conversations display correctly
- [ ] **Filters**: Can filter by date, platform, flagged status
- [ ] **Alerts**: New alerts appear immediately
- [ ] **Email**: Receives alert emails within 1 minute
- [ ] **Payment**: Trial starts correctly, payment flow works
- [ ] **Responsive**: Works on mobile (iPhone, Android)
- [ ] **Performance**: Loads in <2 seconds

### Edge Cases
- [ ] Extension installed but not linked (shows linking instructions)
- [ ] No conversations yet (shows empty state)
- [ ] Very long prompts (>2000 chars) handled correctly
- [ ] Very long responses (>5000 chars) handled correctly
- [ ] Multiple conversations in quick succession (no data loss)
- [ ] Rapid switching between AI platforms (tracks correctly)
- [ ] Extension disabled and re-enabled (persists settings)
- [ ] Trial expires (payment wall appears)
- [ ] Subscription cancelled (graceful degradation)

---

## Debug Procedures

### Extension Not Capturing Data
1. Check console for errors
2. Verify content script is injecting (check Sources tab)
3. Confirm manifest.json permissions correct
4. Test DOM selectors (may have changed)
5. Check background service worker logs

### Data Not Appearing in Dashboard
1. Check Supabase logs for errors
2. Verify API keys in extension
3. Check network tab for failed requests
4. Verify RLS policies allow access
5. Check child_id is correctly stored

### Scoring Algorithm Issues
1. Log all scores to console temporarily
2. Test with known cheating vs learning prompts
3. Adjust weights based on false positives/negatives
4. Consider adding more keywords
5. Document edge cases for V2 ML model

### Payment Not Working
1. Check Stripe dashboard for errors
2. Verify webhook endpoints configured
3. Test with Stripe test cards
4. Check subscription_status updating in database
5. Verify trial logic (dates, grace period)

---

## Code Quality Standards

### Before Committing
- [ ] No console.logs in production code
- [ ] All functions have comments
- [ ] Variables named clearly
- [ ] No hardcoded API keys
- [ ] Error handling for all async operations
- [ ] Mobile responsive (if UI change)

### Git Commit Messages
Use conventional commits:
- `feat: add Claude platform support`
- `fix: resolve scoring algorithm false positives`
- `docs: update README with setup instructions`
- `style: improve alert card styling`
- `refactor: extract scoring logic to utils`

### Code Review (Self)
Before merging to main:
1. Does this feature work as expected?
2. Have I tested edge cases?
3. Is the code readable by others?
4. Could this break existing features?
5. Is it performant?

---

## Resources & References

### Documentation
- Chrome Extension Docs: https://developer.chrome.com/docs/extensions/
- Supabase Docs: https://supabase.com/docs
- Stripe Docs: https://stripe.com/docs
- Tailwind CSS: https://tailwindcss.com/docs
- React Docs: https://react.dev

### Tutorials
- Chrome Extension MV3: https://www.youtube.com/watch?v=...
- Supabase + React: https://supabase.com/docs/guides/getting-started/quickstarts/reactjs
- Stripe Subscriptions: https://stripe.com/docs/billing/subscriptions/build-subscriptions

### Community
- r/webdev - General web development questions
- r/reactjs - React-specific help
- Supabase Discord - Database/auth help
- Chrome Extensions Discord - Extension-specific issues

### AI Assistance
- Use Claude Code for debugging and code generation
- Ask specific questions: "How do I observe DOM changes in a Chrome extension?"
- Share error messages for troubleshooting

---

## Success Criteria

### V1 Launch Success
- ✅ Extension works on all 4 platforms
- ✅ 90%+ accuracy on flagging cheating
- ✅ <5% false positive rate
- ✅ Dashboard loads in <2 seconds
- ✅ No critical bugs in beta testing
- ✅ 10+ paying customers in first month

### Product-Market Fit Indicators
- 📈 <10% monthly churn
- 📈 20%+ trial → paid conversion
- 📈 NPS >40
- 📈 Organic word-of-mouth signups
- 📈 Users requesting features (engaged)

### When to Build V2
**Green lights**:
- 50+ paying customers ($650+ MRR)
- Clear feature requests from users
- Churn <10%
- Strong retention (90-day)

**Red flags**:
- High churn (>20%)
- No organic growth
- Users not engaging with product
- Payment issues/disputes

If V1 succeeds, proceed to V2 roadmap (multiple kids, mobile app, advanced detection).

If V1 struggles, pivot or iterate based on user feedback before building more.