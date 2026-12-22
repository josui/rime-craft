# component-view-transition

Animate UI that appears, leaves, moves, or turns into something else with React's `<ViewTransition>` (React 19.3+).

## When to use it

| The design calls for | Use |
|---|---|
| A page or view change, an element entering or leaving, a list reordering, a skeleton turning into content | `<ViewTransition>` |
| A thumbnail that grows into the detail view (shared element) | `<ViewTransition name>` on both sides |
| Hover, press, focus, a small state change on one element | CSS `transition` |
| Drag, swipe, springs, anything the user can grab mid-way | A gesture or motion library |

The last row follows from how it works: the browser animates snapshots, and a new transition waits for the running one to finish.

Check the installed React version first. Below 19.3, propose the upgrade to the user.

## Bad

```tsx
// 1. A plain setState never animates
// 2. A DOM node above <ViewTransition> blocks enter and exit
function Page() {
  const [open, setOpen] = useState(false)
  return (
    <>
      <button onClick={() => setOpen(!open)}>Details</button>
      {open && (
        <div>
          <ViewTransition><Details /></ViewTransition>
        </div>
      )}
    </>
  )
}
```

## Good

```tsx
import { startTransition, useState, ViewTransition } from 'react'

function Page() {
  const [open, setOpen] = useState(false)
  return (
    <>
      <button onClick={() => startTransition(() => setOpen(!open))}>Details</button>
      {open && (
        <ViewTransition default="none" enter="panel-in" exit="panel-out">
          <Details />
        </ViewTransition>
      )}
    </>
  )
}
```

```css
/* Style by class, with the project's own duration and easing tokens */
::view-transition-new(.panel-in) {
  animation: panel-in var(--duration-enter) var(--ease-out);
}
::view-transition-old(.panel-out) {
  animation: panel-out var(--duration-exit) var(--ease-out);
}

/* React does not do this for you */
@media (prefers-reduced-motion: reduce) {
  ::view-transition-group(*),
  ::view-transition-old(*),
  ::view-transition-new(*) {
    animation: none !important;
  }
}
```

## Patterns

**Shared element**: the same `name` on the leaving and the entering side. A name is unique among everything mounted, so include the id.

```tsx
<ViewTransition name={`photo-${photo.id}`}>
  <img src={photo.thumb} alt={photo.alt} />
</ViewTransition>
```

**List reorder**: each item's outermost node is a `<ViewTransition>` with a stable `key`, with no wrapper element around it.

```tsx
{items.map((item) => (
  <ViewTransition key={item.id}>
    <Card item={item} />
  </ViewTransition>
))}
```

**Skeleton to content**: the fallback appears at once, and only the swap animates.

```tsx
<ViewTransition default="none" update="auto">
  <Suspense fallback={<Skeleton />}>
    <Content />
  </Suspense>
</ViewTransition>
```

**Direction**: call `addTransitionType('forward')` next to the state update inside `startTransition`, then map types to classes: `enter={{ forward: 'from-right', back: 'from-left' }}`.

**Keep state while hidden**: put the `<ViewTransition>` inside `<Activity>` (see `perf-activity`).

## Notes

- What activates it: an update in `startTransition`, a `useDeferredValue` update, or a `<Suspense>` reveal.
- Start from `default="none"` and name the triggers you want. The default cross-fades every update inside the boundary.
- React calls `document.startViewTransition` itself. A manual call elsewhere on the page gets interrupted.
- The browser's back button skips the animation when the router relies on `popstate`; test it.
