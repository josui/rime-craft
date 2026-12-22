# perf-activity

Use `<Activity>` (React 19.2+) to hide UI the user is likely to come back to, such as tabs, sidebars and multi-step forms, while keeping its state and DOM.

## Why

Conditional rendering destroys state and DOM on hide: drafts, scroll positions and expanded sections are lost, and showing it again pays the full mount cost.

## Bad

```tsx
// Leaving the Contact tab throws away the half-written message
{tab === 'home' && <Home />}
{tab === 'contact' && <Contact />}
```

## Good

```tsx
import { Activity } from 'react'

<Activity mode={tab === 'home' ? 'visible' : 'hidden'}>
  <Home />
</Activity>
<Activity mode={tab === 'contact' ? 'visible' : 'hidden'}>
  <Contact />
</Activity>
```

## Notes

- Hidden children get `display: none` and **their Effects are cleaned up**, then re-created on show. Subscriptions and timers pause, so every Effect needs a correct cleanup.
- The DOM stays alive: a hidden `<video>` or `<audio>` keeps playing unless a `useLayoutEffect` cleanup pauses it.
- Hidden children still re-render at low priority, including ones never shown yet. Use this to pre-render the next likely screen; keep plain conditional rendering for UI that is rarely revisited.
