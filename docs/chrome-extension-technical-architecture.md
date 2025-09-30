# Chrome Extension Technical Architecture Guide
## Monitoring AI Chat Platforms (ChatGPT, Claude, Gemini, Perplexity)

**Version:** Manifest V3
**Last Updated:** 2025-09-30
**Purpose:** Technical blueprint for AI Homework Guardian Chrome Extension

---

## Table of Contents
1. [Architecture Overview](#architecture-overview)
2. [Manifest V3 Structure](#manifest-v3-structure)
3. [Content Script Injection Patterns](#content-script-injection-patterns)
4. [DOM Monitoring with MutationObserver](#dom-monitoring-with-mutationobserver)
5. [Message Passing Architecture](#message-passing-architecture)
6. [Data Flow & Storage](#data-flow--storage)
7. [Platform-Specific Considerations](#platform-specific-considerations)
8. [Common Pitfalls & Solutions](#common-pitfalls--solutions)
9. [Privacy & Chrome Web Store Requirements](#privacy--chrome-web-store-requirements)
10. [Code Examples](#code-examples)

---

## Architecture Overview

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Chrome Extension                          │
│                                                              │
│  ┌────────────────┐         ┌──────────────────┐           │
│  │  Content Script │◄───────►│ Service Worker   │           │
│  │  (Per Tab)     │         │  (Background)    │           │
│  │                │         │                  │           │
│  │  - DOM Monitor │         │  - Message Relay │           │
│  │  - Capture Data│         │  - API Requests  │           │
│  │  - MutationObs │         │  - Storage Mgmt  │           │
│  └────────┬───────┘         └────────┬─────────┘           │
│           │                          │                      │
└───────────┼──────────────────────────┼──────────────────────┘
            │                          │
    ┌───────▼────────┐        ┌───────▼────────┐
    │   AI Platform  │        │  External API  │
    │   (chat.openai)│        │  (Your Backend)│
    │   (claude.ai)  │        │                │
    │   (gemini.g..)│        │                │
    └────────────────┘        └────────────────┘
```

### Component Responsibilities

**Content Script (Runs on AI platform pages)**
- Inject into specific AI chat domains
- Monitor DOM for new messages using MutationObserver
- Extract conversation data (user prompts + AI responses)
- Send captured data to service worker
- Minimal storage (use service worker for heavy operations)

**Service Worker (Background, event-driven)**
- Receive messages from content scripts
- Process and validate captured data
- Make external API requests (not blocked by CORS)
- Manage local/cloud storage
- Handle retry logic for failed requests
- Coordinate between multiple tabs

**Popup (Optional)**
- Display extension status
- Allow users to configure settings
- Show recent activity

---

## Manifest V3 Structure

### Complete manifest.json Example

```json
{
  "manifest_version": 3,
  "name": "AI Homework Guardian",
  "version": "1.0.0",
  "description": "Monitor AI chat conversations for academic integrity",

  "permissions": [
    "storage",
    "scripting",
    "alarms"
  ],

  "host_permissions": [
    "https://chat.openai.com/*",
    "https://claude.ai/*",
    "https://gemini.google.com/*",
    "https://www.perplexity.ai/*",
    "https://your-api-backend.com/*"
  ],

  "background": {
    "service_worker": "background.js",
    "type": "module"
  },

  "content_scripts": [
    {
      "matches": [
        "https://chat.openai.com/*",
        "https://claude.ai/*",
        "https://gemini.google.com/*",
        "https://www.perplexity.ai/*"
      ],
      "js": ["content.js"],
      "run_at": "document_idle",
      "all_frames": false
    }
  ],

  "action": {
    "default_popup": "popup.html",
    "default_icon": {
      "16": "icons/icon16.png",
      "48": "icons/icon48.png",
      "128": "icons/icon128.png"
    }
  },

  "icons": {
    "16": "icons/icon16.png",
    "48": "icons/icon48.png",
    "128": "icons/icon128.png"
  }
}
```

### Permission Explanations

| Permission | Purpose | Required? |
|-----------|---------|-----------|
| `storage` | Store captured conversations, settings, queue failed requests | Yes |
| `scripting` | Dynamically inject scripts if needed | Optional |
| `alarms` | Schedule periodic sync/cleanup tasks | Optional |
| `activeTab` | Access current tab on user interaction (alternative to host_permissions) | Alternative |

### Host Permissions Strategy

**Option 1: Specific Domains (Recommended)**
```json
"host_permissions": [
  "https://chat.openai.com/*",
  "https://claude.ai/*"
]
```
- **Pros:** Minimal permissions, less intrusive, better privacy story
- **Cons:** Need to update for each new platform

**Option 2: ActiveTab Permission**
```json
"permissions": ["activeTab"]
```
- **Pros:** No scary permission warnings, only works when user clicks extension
- **Cons:** Can't monitor in background, user must interact with extension

**For AI Homework Guardian:** Use Option 1 with explicit domains for automatic monitoring.

---

## Content Script Injection Patterns

### Basic Content Script Structure

```javascript
// content.js
(function() {
  'use strict';

  // Detect which platform we're on
  const platform = detectPlatform();

  // Platform-specific configuration
  const config = getPlatformConfig(platform);

  // Initialize monitoring
  initializeMonitoring(config);

  console.log(`AI Homework Guardian monitoring ${platform}`);
})();

function detectPlatform() {
  const hostname = window.location.hostname;

  if (hostname.includes('openai.com')) return 'chatgpt';
  if (hostname.includes('claude.ai')) return 'claude';
  if (hostname.includes('gemini.google.com')) return 'gemini';
  if (hostname.includes('perplexity.ai')) return 'perplexity';

  return 'unknown';
}

function getPlatformConfig(platform) {
  const configs = {
    chatgpt: {
      messageContainer: '[data-testid^="conversation-turn"]',
      userMessageSelector: '[data-message-author-role="user"]',
      aiMessageSelector: '[data-message-author-role="assistant"]',
      textSelector: '.markdown',
      observeTarget: 'main'
    },
    claude: {
      messageContainer: '[class*="MessageRow"]',
      userMessageSelector: '[data-role="user"]',
      aiMessageSelector: '[data-role="assistant"]',
      textSelector: '[class*="MessageContent"]',
      observeTarget: 'main'
    },
    gemini: {
      messageContainer: '[class*="message-container"]',
      userMessageSelector: '[data-role="user"]',
      aiMessageSelector: '[data-role="model"]',
      textSelector: '.message-content',
      observeTarget: 'main'
    },
    perplexity: {
      messageContainer: '[class*="Answer"]',
      userMessageSelector: '.query',
      aiMessageSelector: '.answer',
      textSelector: '.content',
      observeTarget: 'main'
    }
  };

  return configs[platform] || configs.chatgpt;
}
```

### Injection Timing

**`run_at` Options:**

1. **`document_idle` (Recommended)**
   - Runs after DOM is loaded but before all resources
   - Balances between early injection and stability
   - Best for most monitoring scenarios

2. **`document_start`**
   - Runs before any DOM is constructed
   - Use when you need to intercept page scripts
   - Can be fragile, DOM not ready yet

3. **`document_end`**
   - Runs after DOM is complete
   - Safe but might miss early content
   - Use if performance is not critical

**For AI Chat Monitoring:** Use `document_idle` to ensure DOM is ready.

---

## DOM Monitoring with MutationObserver

### The Challenge

AI chat platforms are dynamic single-page applications (SPAs) that:
- Add new messages without page reloads
- Use React/Vue/Angular with virtual DOM
- Change CSS classes frequently (styled-components, Tailwind)
- Load messages progressively (streaming)

### MutationObserver Best Practices

```javascript
// content.js - Monitoring implementation

let observer = null;
let processedMessages = new Set(); // Track processed messages to avoid duplicates

function initializeMonitoring(config) {
  // Wait for main container to exist
  const targetNode = waitForElement(config.observeTarget);

  if (!targetNode) {
    console.error('Target node not found');
    return;
  }

  // Create observer
  observer = new MutationObserver((mutations) => {
    handleMutations(mutations, config);
  });

  // Configure what to observe
  const observerConfig = {
    childList: true,        // Watch for added/removed children
    subtree: true,          // Watch all descendants
    characterData: false,   // Don't watch text changes (performance)
    attributes: false       // Don't watch attribute changes (performance)
  };

  // Start observing
  observer.observe(targetNode, observerConfig);

  // Process existing messages on page load
  processExistingMessages(config);

  console.log('MutationObserver started');
}

function handleMutations(mutations, config) {
  // Batch process mutations to avoid performance issues
  const addedNodes = [];

  for (const mutation of mutations) {
    if (mutation.type === 'childList') {
      addedNodes.push(...mutation.addedNodes);
    }
  }

  // Use requestIdleCallback for performance
  if (window.requestIdleCallback) {
    requestIdleCallback(() => {
      processAddedNodes(addedNodes, config);
    });
  } else {
    // Fallback for browsers without requestIdleCallback
    setTimeout(() => {
      processAddedNodes(addedNodes, config);
    }, 100);
  }
}

function processAddedNodes(nodes, config) {
  for (const node of nodes) {
    // Only process element nodes
    if (node.nodeType !== Node.ELEMENT_NODE) continue;

    // Check if it's a message container or contains one
    const messageContainers = node.matches?.(config.messageContainer)
      ? [node]
      : node.querySelectorAll?.(config.messageContainer) || [];

    for (const container of messageContainers) {
      processMessage(container, config);
    }
  }
}

function processMessage(element, config) {
  // Generate unique ID for message (to avoid reprocessing)
  const messageId = generateMessageId(element);

  if (processedMessages.has(messageId)) {
    return; // Already processed
  }

  processedMessages.add(messageId);

  // Extract message data
  const messageData = extractMessageData(element, config);

  if (messageData) {
    // Send to service worker
    sendMessageToBackground(messageData);
  }
}

function generateMessageId(element) {
  // Use multiple attributes to create stable ID
  const text = element.textContent?.substring(0, 50) || '';
  const timestamp = element.querySelector('time')?.getAttribute('datetime') || '';
  const position = Array.from(element.parentNode?.children || []).indexOf(element);

  return `${text}_${timestamp}_${position}`.replace(/\s+/g, '_');
}

function extractMessageData(element, config) {
  try {
    // Determine if user or AI message
    const isUserMessage = element.matches(config.userMessageSelector) ||
                          element.querySelector(config.userMessageSelector);
    const isAIMessage = element.matches(config.aiMessageSelector) ||
                        element.querySelector(config.aiMessageSelector);

    if (!isUserMessage && !isAIMessage) {
      return null; // Not a message we care about
    }

    // Extract text content
    const textElement = element.querySelector(config.textSelector) || element;
    const text = textElement.innerText || textElement.textContent;

    // Extract metadata
    const timestamp = new Date().toISOString();
    const role = isUserMessage ? 'user' : 'assistant';

    return {
      role,
      content: text.trim(),
      timestamp,
      platform: detectPlatform(),
      url: window.location.href,
      conversationId: extractConversationId()
    };
  } catch (error) {
    console.error('Error extracting message:', error);
    return null;
  }
}

function extractConversationId() {
  // Extract from URL if possible
  const urlParts = window.location.pathname.split('/');
  return urlParts[urlParts.length - 1] || 'unknown';
}

function processExistingMessages(config) {
  // Process messages already on page
  const existingMessages = document.querySelectorAll(config.messageContainer);

  for (const message of existingMessages) {
    processMessage(message, config);
  }
}

// Utility: Wait for element to appear
function waitForElement(selector, timeout = 10000) {
  return new Promise((resolve) => {
    const element = document.querySelector(selector);
    if (element) {
      resolve(element);
      return;
    }

    const observer = new MutationObserver(() => {
      const element = document.querySelector(selector);
      if (element) {
        observer.disconnect();
        resolve(element);
      }
    });

    observer.observe(document.body, {
      childList: true,
      subtree: true
    });

    // Timeout fallback
    setTimeout(() => {
      observer.disconnect();
      resolve(null);
    }, timeout);
  });
}

// Cleanup on page unload
window.addEventListener('beforeunload', () => {
  if (observer) {
    observer.disconnect();
    observer = null;
  }
  processedMessages.clear();
});
```

### Performance Considerations

**Memory Leaks Prevention:**
1. **Always disconnect observers** when no longer needed
2. **Clear tracking sets** periodically
3. **Limit stored references** to DOM elements
4. **Use WeakMap** for DOM-to-data associations

```javascript
// Better memory management
const messageDataMap = new WeakMap(); // Automatically GC'd when element is removed

function storeMessageData(element, data) {
  messageDataMap.set(element, data);
}

// Periodic cleanup
setInterval(() => {
  // Keep only recent message IDs (last 1000)
  if (processedMessages.size > 1000) {
    const array = Array.from(processedMessages);
    processedMessages = new Set(array.slice(-1000));
  }
}, 60000); // Every minute
```

**CPU Usage Optimization:**
1. **Use `requestIdleCallback`** for non-critical processing
2. **Throttle/debounce** mutation callbacks
3. **Avoid expensive queries** in hot paths
4. **Batch DOM reads/writes**

```javascript
// Debounced mutation handler
let mutationTimeout;
const DEBOUNCE_DELAY = 300; // ms

function debouncedHandleMutations(mutations, config) {
  clearTimeout(mutationTimeout);

  mutationTimeout = setTimeout(() => {
    handleMutations(mutations, config);
  }, DEBOUNCE_DELAY);
}
```

---

## Message Passing Architecture

### Content Script → Service Worker Communication

**One-Time Messages (Simple Request/Response):**

```javascript
// content.js - Sending message
function sendMessageToBackground(messageData) {
  chrome.runtime.sendMessage({
    type: 'NEW_MESSAGE_CAPTURED',
    data: messageData
  }, (response) => {
    if (chrome.runtime.lastError) {
      console.error('Error sending message:', chrome.runtime.lastError);
      // Queue for retry
      queueFailedMessage(messageData);
      return;
    }

    if (response?.success) {
      console.log('Message sent successfully');
    }
  });
}

// background.js - Receiving message
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
  if (message.type === 'NEW_MESSAGE_CAPTURED') {
    handleCapturedMessage(message.data, sender.tab)
      .then(result => {
        sendResponse({ success: true, result });
      })
      .catch(error => {
        console.error('Error handling message:', error);
        sendResponse({ success: false, error: error.message });
      });

    // Return true to indicate async response
    return true;
  }
});
```

**Long-Lived Connections (Continuous Communication):**

```javascript
// content.js - Establishing connection
let port = null;

function connectToBackground() {
  port = chrome.runtime.connect({ name: 'conversation-monitor' });

  port.onMessage.addListener((message) => {
    handleBackgroundMessage(message);
  });

  port.onDisconnect.addListener(() => {
    console.log('Port disconnected, reconnecting...');
    setTimeout(connectToBackground, 1000);
  });

  // Send initial handshake
  port.postMessage({
    type: 'CONTENT_SCRIPT_READY',
    platform: detectPlatform(),
    url: window.location.href
  });
}

function sendViaPort(data) {
  if (port) {
    port.postMessage({
      type: 'MESSAGE_DATA',
      data
    });
  } else {
    console.error('Port not connected');
    queueFailedMessage(data);
  }
}

// background.js - Handling connections
chrome.runtime.onConnect.addListener((port) => {
  if (port.name === 'conversation-monitor') {
    console.log('Content script connected:', port.sender.tab.id);

    port.onMessage.addListener((message) => {
      if (message.type === 'CONTENT_SCRIPT_READY') {
        console.log('Content script ready on:', message.platform);
      } else if (message.type === 'MESSAGE_DATA') {
        handleCapturedMessage(message.data, port.sender.tab);
      }
    });

    port.onDisconnect.addListener(() => {
      console.log('Content script disconnected');
    });
  }
});
```

### When to Use Each Pattern

| Use Case | Pattern | Reason |
|----------|---------|--------|
| Occasional data capture | One-time messages | Simpler, less overhead |
| Continuous monitoring | Long-lived connection | Persistent channel, faster |
| Large data transfers | One-time with streaming | Can send larger payloads |
| Real-time updates | Long-lived connection | Bi-directional, low latency |

**For AI Chat Monitoring:** Use **one-time messages** for each captured message. It's simpler and sufficient for sporadic captures.

---

## Data Flow & Storage

### Storage Architecture

```
┌──────────────────────────────────────────────────────────┐
│                    Storage Layer                          │
│                                                           │
│  ┌─────────────────────┐      ┌────────────────────┐    │
│  │  chrome.storage.    │      │  chrome.storage.   │    │
│  │  local              │      │  sync              │    │
│  │                     │      │                    │    │
│  │  - Captured msgs    │      │  - User settings   │    │
│  │  - Failed queue     │      │  - Parent config   │    │
│  │  - Sync status      │      │                    │    │
│  │  (Unlimited size)   │      │  (100KB limit)     │    │
│  └─────────────────────┘      └────────────────────┘    │
│                                                           │
│  ┌─────────────────────┐                                 │
│  │  IndexedDB          │                                 │
│  │  (Optional)         │                                 │
│  │                     │                                 │
│  │  - Large message    │                                 │
│  │    history          │                                 │
│  │  - Offline queue    │                                 │
│  │  (Multi-GB capable) │                                 │
│  └─────────────────────┘                                 │
└──────────────────────────────────────────────────────────┘
```

### chrome.storage.local Implementation

```javascript
// background.js - Storage operations

async function handleCapturedMessage(messageData, tab) {
  try {
    // Validate data
    if (!validateMessageData(messageData)) {
      throw new Error('Invalid message data');
    }

    // Add metadata
    const enrichedData = {
      ...messageData,
      capturedAt: Date.now(),
      tabId: tab.id,
      childId: await getChildId(tab)
    };

    // Try to send to backend immediately
    try {
      await sendToBackendAPI(enrichedData);
      console.log('Sent to backend successfully');

      // Store with sent flag
      await storeMessage(enrichedData, { sent: true });
    } catch (error) {
      console.error('Failed to send to backend:', error);

      // Queue for retry
      await storeMessage(enrichedData, { sent: false });
      await addToRetryQueue(enrichedData);
    }

    return { success: true };
  } catch (error) {
    console.error('Error handling message:', error);
    throw error;
  }
}

async function storeMessage(messageData, metadata) {
  const { local } = chrome.storage;

  // Get existing messages
  const result = await local.get(['messages']);
  const messages = result.messages || [];

  // Add new message
  messages.push({
    id: generateUniqueId(),
    ...messageData,
    ...metadata,
    storedAt: Date.now()
  });

  // Keep only last 1000 messages locally (or implement pagination)
  const trimmed = messages.slice(-1000);

  // Store back
  await local.set({ messages: trimmed });
}

async function addToRetryQueue(messageData) {
  const { local } = chrome.storage;

  const result = await local.get(['retryQueue']);
  const queue = result.retryQueue || [];

  queue.push({
    id: generateUniqueId(),
    data: messageData,
    retries: 0,
    nextRetry: Date.now() + 60000, // Retry in 1 minute
    addedAt: Date.now()
  });

  await local.set({ retryQueue: queue });

  // Schedule retry alarm
  scheduleRetry();
}

function scheduleRetry() {
  chrome.alarms.create('retry-failed-messages', {
    delayInMinutes: 1,
    periodInMinutes: 5
  });
}

// Retry failed messages periodically
chrome.alarms.onAlarm.addListener(async (alarm) => {
  if (alarm.name === 'retry-failed-messages') {
    await retryFailedMessages();
  }
});

async function retryFailedMessages() {
  const { local } = chrome.storage;
  const result = await local.get(['retryQueue']);
  const queue = result.retryQueue || [];

  if (queue.length === 0) return;

  const now = Date.now();
  const newQueue = [];

  for (const item of queue) {
    if (item.nextRetry > now) {
      newQueue.push(item);
      continue;
    }

    try {
      await sendToBackendAPI(item.data);
      console.log('Retry successful for message:', item.id);

      // Update stored message
      await updateMessageStatus(item.data, { sent: true });
    } catch (error) {
      console.error('Retry failed:', error);

      item.retries++;

      // Exponential backoff: 1m, 2m, 4m, 8m, max 30m
      const backoffMinutes = Math.min(Math.pow(2, item.retries), 30);
      item.nextRetry = now + (backoffMinutes * 60000);

      // Give up after 10 retries (about 17 hours)
      if (item.retries < 10) {
        newQueue.push(item);
      } else {
        console.error('Giving up on message after 10 retries:', item.id);
      }
    }
  }

  await local.set({ retryQueue: newQueue });
}
```

### Backend API Communication

```javascript
// background.js - API requests

async function sendToBackendAPI(messageData) {
  const apiUrl = 'https://your-api-backend.com/api/v1/conversations';

  // Get auth token
  const { sync } = chrome.storage;
  const result = await sync.get(['authToken']);
  const authToken = result.authToken;

  if (!authToken) {
    throw new Error('No auth token available');
  }

  const response = await fetch(apiUrl, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${authToken}`
    },
    body: JSON.stringify(messageData)
  });

  if (!response.ok) {
    throw new Error(`API request failed: ${response.status}`);
  }

  return await response.json();
}

// Note: Service workers can make fetch requests without CORS issues
// as long as host_permissions include the API domain
```

### IndexedDB for Large Data (Optional)

```javascript
// storage-db.js - IndexedDB wrapper

class ConversationDB {
  constructor() {
    this.dbName = 'AIHomeworkGuardian';
    this.version = 1;
    this.db = null;
  }

  async init() {
    return new Promise((resolve, reject) => {
      const request = indexedDB.open(this.dbName, this.version);

      request.onerror = () => reject(request.error);
      request.onsuccess = () => {
        this.db = request.result;
        resolve();
      };

      request.onupgradeneeded = (event) => {
        const db = event.target.result;

        // Create object stores
        if (!db.objectStoreNames.contains('messages')) {
          const messageStore = db.createObjectStore('messages', {
            keyPath: 'id',
            autoIncrement: true
          });
          messageStore.createIndex('timestamp', 'timestamp');
          messageStore.createIndex('platform', 'platform');
          messageStore.createIndex('conversationId', 'conversationId');
          messageStore.createIndex('sent', 'metadata.sent');
        }
      };
    });
  }

  async addMessage(messageData) {
    return new Promise((resolve, reject) => {
      const transaction = this.db.transaction(['messages'], 'readwrite');
      const store = transaction.objectStore('messages');
      const request = store.add(messageData);

      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    });
  }

  async getUnsentMessages() {
    return new Promise((resolve, reject) => {
      const transaction = this.db.transaction(['messages'], 'readonly');
      const store = transaction.objectStore('messages');
      const index = store.index('sent');
      const request = index.getAll(false);

      request.onsuccess = () => resolve(request.result);
      request.onerror = () => reject(request.error);
    });
  }

  async markAsSent(messageId) {
    return new Promise((resolve, reject) => {
      const transaction = this.db.transaction(['messages'], 'readwrite');
      const store = transaction.objectStore('messages');
      const request = store.get(messageId);

      request.onsuccess = () => {
        const message = request.result;
        message.metadata.sent = true;
        message.metadata.sentAt = Date.now();

        const updateRequest = store.put(message);
        updateRequest.onsuccess = () => resolve();
        updateRequest.onerror = () => reject(updateRequest.error);
      };

      request.onerror = () => reject(request.error);
    });
  }
}

// Usage in background.js
const db = new ConversationDB();
await db.init();
```

### Storage Strategy Recommendations

**For AI Homework Guardian:**

1. **chrome.storage.local** for:
   - Recent messages (last 1000)
   - Retry queue
   - Sync status

2. **chrome.storage.sync** for:
   - User settings
   - Parent configuration
   - Auth tokens

3. **IndexedDB** (optional) for:
   - Complete message history
   - Offline queue (if extended offline support needed)

4. **Backend API** as primary storage:
   - All captured data sent ASAP
   - Local storage is just a buffer/cache

---

## Platform-Specific Considerations

### ChatGPT (chat.openai.com)

**DOM Structure Insights:**
- Uses React with dynamic class names (styled-components)
- Messages have `data-testid` attributes (more stable)
- Conversation ID in URL: `/c/{conversation-id}`
- Streaming responses (messages appear incrementally)

**Recommended Selectors:**
```javascript
{
  messageContainer: '[data-testid^="conversation-turn"]',
  userMessage: '[data-message-author-role="user"]',
  aiMessage: '[data-message-author-role="assistant"]',
  textContent: '.markdown, .prose'
}
```

**Challenges:**
- Streaming: Messages added character by character
- Code blocks: Separate elements with syntax highlighting
- Regenerate: Same message slot updated

**Solutions:**
```javascript
// Wait for streaming to complete
function isMessageComplete(element) {
  // Check for completion indicator
  return element.querySelector('[data-message-complete="true"]') !== null;
}

// Capture streaming message when done
function observeStreamingMessage(element, config) {
  let captureTimeout;

  const streamObserver = new MutationObserver(() => {
    clearTimeout(captureTimeout);

    // Capture after 2 seconds of no changes
    captureTimeout = setTimeout(() => {
      processMessage(element, config);
      streamObserver.disconnect();
    }, 2000);
  });

  streamObserver.observe(element, {
    childList: true,
    subtree: true,
    characterData: true
  });
}
```

### Claude (claude.ai)

**DOM Structure Insights:**
- React-based with class name prefixes
- Conversation ID in URL: `/chat/{conversation-id}`
- Message roles marked in DOM

**Recommended Selectors:**
```javascript
{
  messageContainer: '[class*="MessageRow"]',
  userMessage: '[data-is-user-message="true"]',
  aiMessage: '[data-is-user-message="false"]',
  textContent: '[class*="MessageContent"]'
}
```

**Challenges:**
- Class names change between updates
- Artifacts/code execution results in separate containers

**Solutions:**
- Use attribute selectors over class names
- Look for `data-*` attributes that are more stable
- Test regularly for UI changes

### Gemini (gemini.google.com)

**DOM Structure Insights:**
- Angular/Material UI components
- Role-based message identification
- Search history integration

**Recommended Selectors:**
```javascript
{
  messageContainer: 'message-content',
  userMessage: '[data-role="user"]',
  aiMessage: '[data-role="model"]',
  textContent: '.message-text'
}
```

**Challenges:**
- Multiple response modes (concise, balanced, detailed)
- Image/multimodal content

### Perplexity (perplexity.ai)

**DOM Structure Insights:**
- Next.js application
- Citations and sources inline
- Pro search vs regular

**Recommended Selectors:**
```javascript
{
  queryContainer: '.query-container',
  answerContainer: '.answer-container',
  textContent: '.prose',
  sources: '.citation'
}
```

**Challenges:**
- Multiple search passes
- Related questions generated dynamically

---

## Common Pitfalls & Solutions

### 1. UI Changes Breaking Extension

**Problem:** AI platforms update frequently, breaking CSS selectors.

**Solutions:**
```javascript
// Multi-strategy selector approach
function findMessages(config) {
  // Try strategies in order of reliability
  const strategies = [
    () => document.querySelectorAll(config.primarySelector),
    () => document.querySelectorAll(config.fallbackSelector),
    () => findByStructure(config),
    () => findByContent(config)
  ];

  for (const strategy of strategies) {
    const result = strategy();
    if (result && result.length > 0) {
      return result;
    }
  }

  return [];
}

// Structure-based fallback
function findByStructure(config) {
  // Look for common patterns like:
  // container > avatar + content
  return document.querySelectorAll('div[role="article"]');
}

// Use multiple selector attributes
const robustSelector = [
  '[data-testid="message"]',
  '[role="article"]',
  '[aria-label*="message"]',
  '.message-container'
].join(', ');
```

### 2. Memory Leaks from MutationObserver

**Problem:** Observer keeps references to DOM elements, preventing GC.

**Solutions:**
```javascript
// Use WeakMap for element associations
const messageCache = new WeakMap();

// Disconnect observer when not needed
window.addEventListener('visibilitychange', () => {
  if (document.hidden && observer) {
    observer.disconnect();
  } else if (!document.hidden) {
    initializeMonitoring(config);
  }
});

// Periodic cleanup
setInterval(() => {
  if (processedMessages.size > 1000) {
    const recent = Array.from(processedMessages).slice(-1000);
    processedMessages = new Set(recent);
  }
}, 300000); // Every 5 minutes
```

### 3. Service Worker Lifecycle Issues

**Problem:** Service workers terminate after inactivity, losing state.

**Solutions:**
```javascript
// Persist all state to chrome.storage
async function saveState() {
  await chrome.storage.local.set({
    lastSync: Date.now(),
    activeConnections: Array.from(connections.keys())
  });
}

// Restore state on startup
chrome.runtime.onStartup.addListener(async () => {
  const { lastSync, activeConnections } = await chrome.storage.local.get([
    'lastSync',
    'activeConnections'
  ]);

  console.log('Service worker restarted, last sync:', new Date(lastSync));

  // Resume any pending operations
  await retryFailedMessages();
});

// Keep service worker alive during critical operations
let keepAliveInterval;

function startCriticalOperation() {
  keepAliveInterval = setInterval(() => {
    chrome.runtime.getPlatformInfo(() => {}); // Dummy call
  }, 20000); // Every 20 seconds
}

function endCriticalOperation() {
  clearInterval(keepAliveInterval);
}
```

### 4. CORS Errors When Calling APIs

**Problem:** Content scripts subject to page's CORS policy.

**Solution:**
```javascript
// DON'T: Make API calls from content script
// fetch('https://api.example.com/data'); // Will fail with CORS

// DO: Make API calls from service worker
// content.js
chrome.runtime.sendMessage({
  type: 'API_REQUEST',
  url: 'https://api.example.com/data',
  method: 'POST',
  data: messageData
});

// background.js
chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
  if (message.type === 'API_REQUEST') {
    fetch(message.url, {
      method: message.method,
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(message.data)
    })
    .then(res => res.json())
    .then(data => sendResponse({ success: true, data }))
    .catch(error => sendResponse({ success: false, error: error.message }));

    return true; // Async response
  }
});
```

### 5. Duplicate Message Captures

**Problem:** Same message captured multiple times due to DOM updates.

**Solutions:**
```javascript
// Generate stable message IDs
function generateMessageId(element) {
  // Use multiple stable attributes
  const attributes = [
    element.getAttribute('data-message-id'),
    element.getAttribute('id'),
    element.textContent.substring(0, 100),
    element.parentElement.children.indexOf(element)
  ];

  return attributes.filter(Boolean).join('_');
}

// Track processed messages with Set
const processedIds = new Set();

function processMessage(element, config) {
  const id = generateMessageId(element);

  if (processedIds.has(id)) {
    return; // Already processed
  }

  processedIds.add(id);

  // ... process message
}
```

---

## Privacy & Chrome Web Store Requirements

### Chrome Web Store Rejection Reasons

**Common Issues:**

1. **Excessive Permissions**
   - Requesting more permissions than needed
   - Using broad host permissions like `<all_urls>`

2. **Missing Privacy Policy**
   - Required when collecting user data
   - Must be linked in manifest and store listing

3. **Unclear Data Usage**
   - Not explaining what data is collected
   - Not specifying how data is used

4. **Insufficient Justification**
   - Each permission needs clear justification in store listing

### How to Pass Review

**1. Minimal Permissions**
```json
{
  "host_permissions": [
    "https://chat.openai.com/*",
    "https://claude.ai/*"
  ]
}
```
Don't use:
```json
{
  "host_permissions": ["<all_urls>"]
}
```

**2. Clear Privacy Policy**

Required sections:
- What data is collected (conversation content, timestamps)
- Why it's collected (parental monitoring for academic integrity)
- Where it's sent (your backend servers)
- Who has access (parent accounts only)
- How long it's stored (retention policy)
- User rights (deletion, access, export)

**3. Store Listing Justification**

For each permission, explain:
```
Permission: storage
Justification: We store captured conversation data locally before
syncing to parent dashboard. Required to ensure data isn't lost
if network is unavailable.

Permission: https://chat.openai.com/*
Justification: We monitor ChatGPT conversations to help parents
detect potential homework cheating. This is the core functionality
of the extension.
```

**4. Prominent User Disclosure**

Display on first install:
```javascript
chrome.runtime.onInstalled.addListener((details) => {
  if (details.reason === 'install') {
    chrome.tabs.create({
      url: chrome.runtime.getURL('welcome.html')
    });
  }
});
```

Welcome page should clearly state:
- This extension monitors AI chat conversations
- Data is sent to parent accounts
- User should only install if authorized by parent/school

### Data Collection Best Practices

**1. Minimize Data Collection**
```javascript
// Only capture what's needed
const messageData = {
  role: 'user',
  content: text,                    // Necessary
  timestamp: Date.now(),            // Necessary
  platform: 'chatgpt',              // Necessary
  // conversationTitle: '...',      // Not needed
  // userAgent: '...',              // Not needed
  // fullURL: '...'                 // Not needed (just domain)
};
```

**2. Encrypt Sensitive Data**
```javascript
// Encrypt before storing/sending
async function encryptData(data) {
  const key = await getEncryptionKey();
  const encoded = new TextEncoder().encode(JSON.stringify(data));
  const encrypted = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv: new Uint8Array(12) },
    key,
    encoded
  );
  return btoa(String.fromCharCode(...new Uint8Array(encrypted)));
}
```

**3. User Consent Tracking**
```javascript
// Track consent
async function checkConsent() {
  const { consent } = await chrome.storage.local.get(['consent']);

  if (!consent || !consent.accepted) {
    // Show consent dialog
    await showConsentDialog();
  }
}

async function showConsentDialog() {
  // Open consent page
  await chrome.tabs.create({
    url: chrome.runtime.getURL('consent.html')
  });
}
```

**4. Data Deletion on Uninstall**
```javascript
chrome.runtime.setUninstallURL('https://your-site.com/uninstall', () => {
  // Clear local data
  chrome.storage.local.clear();
  chrome.storage.sync.clear();

  // Note: Also delete from backend when user visits uninstall page
});
```

---

## Code Examples

### Complete Working Example

#### manifest.json
```json
{
  "manifest_version": 3,
  "name": "AI Homework Guardian",
  "version": "1.0.0",
  "description": "Monitor AI conversations for academic integrity",
  "permissions": ["storage", "alarms"],
  "host_permissions": [
    "https://chat.openai.com/*",
    "https://claude.ai/*",
    "https://gemini.google.com/*",
    "https://www.perplexity.ai/*",
    "https://api.aihomeworkguardian.com/*"
  ],
  "background": {
    "service_worker": "background.js",
    "type": "module"
  },
  "content_scripts": [
    {
      "matches": [
        "https://chat.openai.com/*",
        "https://claude.ai/*",
        "https://gemini.google.com/*",
        "https://www.perplexity.ai/*"
      ],
      "js": ["content.js"],
      "run_at": "document_idle"
    }
  ],
  "action": {
    "default_popup": "popup.html"
  },
  "icons": {
    "16": "icons/icon16.png",
    "48": "icons/icon48.png",
    "128": "icons/icon128.png"
  }
}
```

#### content.js (Simplified)
```javascript
(function() {
  'use strict';

  const platform = detectPlatform();
  const config = getPlatformConfig(platform);
  let observer = null;
  const processedIds = new Set();

  function detectPlatform() {
    const host = window.location.hostname;
    if (host.includes('openai.com')) return 'chatgpt';
    if (host.includes('claude.ai')) return 'claude';
    if (host.includes('gemini.google.com')) return 'gemini';
    if (host.includes('perplexity.ai')) return 'perplexity';
    return 'unknown';
  }

  function getPlatformConfig(platform) {
    const configs = {
      chatgpt: {
        container: '[data-testid^="conversation-turn"]',
        text: '.markdown',
        observe: 'main'
      },
      claude: {
        container: '[class*="MessageRow"]',
        text: '[class*="MessageContent"]',
        observe: 'main'
      }
    };
    return configs[platform] || configs.chatgpt;
  }

  function init() {
    const target = document.querySelector(config.observe);
    if (!target) {
      setTimeout(init, 1000);
      return;
    }

    observer = new MutationObserver((mutations) => {
      for (const mutation of mutations) {
        for (const node of mutation.addedNodes) {
          if (node.nodeType === Node.ELEMENT_NODE) {
            checkForMessages(node);
          }
        }
      }
    });

    observer.observe(target, {
      childList: true,
      subtree: true
    });

    // Process existing
    document.querySelectorAll(config.container).forEach(checkForMessages);
  }

  function checkForMessages(element) {
    const messages = element.matches?.(config.container)
      ? [element]
      : element.querySelectorAll?.(config.container) || [];

    messages.forEach(processMessage);
  }

  function processMessage(element) {
    const text = element.querySelector(config.text)?.innerText;
    if (!text) return;

    const id = text.substring(0, 50);
    if (processedIds.has(id)) return;

    processedIds.add(id);

    chrome.runtime.sendMessage({
      type: 'MESSAGE_CAPTURED',
      data: {
        content: text,
        timestamp: Date.now(),
        platform,
        url: window.location.href
      }
    });
  }

  init();
})();
```

#### background.js (Simplified)
```javascript
const API_URL = 'https://api.aihomeworkguardian.com/v1/messages';

chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
  if (message.type === 'MESSAGE_CAPTURED') {
    handleMessage(message.data, sender.tab)
      .then(() => sendResponse({ success: true }))
      .catch(error => sendResponse({ success: false, error: error.message }));
    return true;
  }
});

async function handleMessage(data, tab) {
  console.log('Message captured:', data);

  try {
    // Send to API
    await sendToAPI(data);

    // Store with sent flag
    await storeMessage({ ...data, sent: true });
  } catch (error) {
    console.error('Failed to send:', error);

    // Queue for retry
    await storeMessage({ ...data, sent: false });
    await queueForRetry(data);
  }
}

async function sendToAPI(data) {
  const { authToken } = await chrome.storage.sync.get(['authToken']);

  const response = await fetch(API_URL, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${authToken}`
    },
    body: JSON.stringify(data)
  });

  if (!response.ok) {
    throw new Error(`API error: ${response.status}`);
  }

  return response.json();
}

async function storeMessage(data) {
  const { messages = [] } = await chrome.storage.local.get(['messages']);
  messages.push({ ...data, storedAt: Date.now() });

  // Keep last 1000
  const trimmed = messages.slice(-1000);
  await chrome.storage.local.set({ messages: trimmed });
}

async function queueForRetry(data) {
  const { retryQueue = [] } = await chrome.storage.local.get(['retryQueue']);
  retryQueue.push({
    data,
    retries: 0,
    nextRetry: Date.now() + 60000
  });
  await chrome.storage.local.set({ retryQueue });

  chrome.alarms.create('retry', { delayInMinutes: 1 });
}

chrome.alarms.onAlarm.addListener(async (alarm) => {
  if (alarm.name === 'retry') {
    await processRetryQueue();
  }
});

async function processRetryQueue() {
  const { retryQueue = [] } = await chrome.storage.local.get(['retryQueue']);
  const newQueue = [];

  for (const item of retryQueue) {
    if (item.nextRetry > Date.now()) {
      newQueue.push(item);
      continue;
    }

    try {
      await sendToAPI(item.data);
      console.log('Retry successful');
    } catch (error) {
      item.retries++;
      if (item.retries < 10) {
        item.nextRetry = Date.now() + Math.pow(2, item.retries) * 60000;
        newQueue.push(item);
      }
    }
  }

  await chrome.storage.local.set({ retryQueue: newQueue });
}
```

---

## Additional Resources

### Official Documentation
- [Chrome Extension Manifest V3](https://developer.chrome.com/docs/extensions/mv3/intro/)
- [Content Scripts Guide](https://developer.chrome.com/docs/extensions/mv3/content_scripts/)
- [Message Passing](https://developer.chrome.com/docs/extensions/mv3/messaging/)
- [chrome.storage API](https://developer.chrome.com/docs/extensions/reference/storage/)
- [Service Workers in Extensions](https://developer.chrome.com/docs/extensions/mv3/service_workers/)

### GitHub Examples
- [ChatGPT Exporter](https://github.com/pionxzh/chatgpt-exporter) - Export conversations
- [Superpower ChatGPT](https://github.com/saeedezzati/superpower-chatgpt) - Auto-sync conversations
- [ChatGPT Chrome Extension](https://github.com/gragland/chatgpt-chrome-extension) - Integration patterns

### Tools & Testing
- [Chrome Extensions Debugger](chrome://extensions)
- [Service Worker Inspector](chrome://serviceworker-internals)
- [Storage Inspector](chrome://storage-internals)
- [Network Monitor](Chrome DevTools Network tab)

### Web Standards
- [MutationObserver API](https://developer.mozilla.org/en-US/docs/Web/API/MutationObserver)
- [IndexedDB API](https://developer.mozilla.org/en-US/docs/Web/API/IndexedDB_API)
- [Fetch API](https://developer.mozilla.org/en-US/docs/Web/API/Fetch_API)
- [Web Crypto API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Crypto_API)

---

## Summary: Key Recommendations for AI Homework Guardian

### Architecture Decisions

1. **Manifest Structure**
   - Explicit host permissions for ChatGPT, Claude, Gemini, Perplexity
   - Minimal permissions (storage, alarms)
   - Service worker for background processing

2. **Content Script Strategy**
   - Inject via manifest content_scripts (automatic)
   - Use `document_idle` for reliable DOM access
   - Platform detection with config-based selectors
   - MutationObserver for dynamic content

3. **Data Capture Approach**
   - Multi-strategy selectors (data-* attributes preferred)
   - Deduplicate with message ID tracking
   - Handle streaming/progressive content
   - Extract minimal necessary data

4. **Communication Pattern**
   - One-time messages for each captured message
   - Service worker handles API requests
   - Content script → Service Worker → Backend API

5. **Storage Strategy**
   - chrome.storage.local for message buffer (last 1000)
   - chrome.storage.sync for settings
   - Backend API as primary storage
   - Retry queue with exponential backoff

6. **Performance**
   - Disconnect observers when tab hidden
   - Use requestIdleCallback for processing
   - WeakMap for element associations
   - Periodic cleanup of tracked IDs

7. **Privacy Compliance**
   - Clear privacy policy
   - Minimal data collection
   - Prominent user disclosure
   - Data encryption in transit
   - Deletion on uninstall

### Next Steps

1. Build basic extension with ChatGPT support
2. Test selector stability over time
3. Add other platforms incrementally
4. Implement robust error handling
5. Add comprehensive logging
6. Test offline/online transitions
7. Prepare store listing with justifications
8. Submit for review with privacy policy

---

**End of Technical Architecture Guide**