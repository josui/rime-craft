---
name: rime-react
description: Use when writing, reviewing, or refactoring React components, hooks, or data-fetching patterns. Covers effect discipline, component composition, view transition animations, performance optimization, and data flow. Applies to any React project (Vite, Next.js, React Router, etc.).
---

# React Component Rules

Framework-agnostic React component development rules. Covers 4 groups, 20 rules total: Effect Discipline, Component Structure, Performance, and Data & Boundaries.

## Rules Index

### Effect Discipline — "useEffect is not a lifecycle hook"

| Rule | Summary | Priority |
|------|---------|----------|
| [effect-derive-state](rules/effect-derive-state.md) | Compute derived state inline, never sync via Effect | critical |
| [effect-use-event-handler](rules/effect-use-event-handler.md) | Side effects from user actions belong in event handlers | critical |
| [effect-data-fetching](rules/effect-data-fetching.md) | Use a data-fetching library, not raw Effect + fetch; share requests by key | critical |
| [effect-external-sync](rules/effect-external-sync.md) | Effects sync external systems; list every dependency, `useEffectEvent` for latest values | critical |
| [effect-reset-with-key](rules/effect-reset-with-key.md) | Reset component state with key prop, not Effect | critical |

### Component Structure — "Composition over configuration"

| Rule | Summary | Priority |
|------|---------|----------|
| [component-no-inline-def](rules/component-no-inline-def.md) | Never define components inside other components | critical |
| [component-composition](rules/component-composition.md) | Prefer composition (children) over boolean prop sprawl | recommended |
| [component-compound](rules/component-compound.md) | Use compound component pattern for complex UI | recommended |
| [component-state-lifting](rules/component-state-lifting.md) | Lift state to nearest common ancestor or provider | recommended |
| [component-conditional-render](rules/component-conditional-render.md) | Guard && renders against numeric falsy values (0, NaN) | critical |
| [component-ref-prop](rules/component-ref-prop.md) | React 19+: take `ref` as a prop instead of `forwardRef` | recommended |
| [component-view-transition](rules/component-view-transition.md) | React 19.3+: animate enter, exit, reorder, shared elements with `<ViewTransition>` | recommended |

### Performance — "Measure first, optimize second"

| Rule | Summary | Priority |
|------|---------|----------|
| [perf-memo-strategy](rules/perf-memo-strategy.md) | Check for React Compiler first. With it: plain code. Without: memo for expensive work only | recommended |
| [perf-stable-references](rules/perf-stable-references.md) | Functional setState, hoisted defaults, useRef for transient values, lazy init | recommended |
| [perf-bundle-imports](rules/perf-bundle-imports.md) | Avoid barrel imports; defer third-party scripts post-hydration | critical |
| [perf-lazy-loading](rules/perf-lazy-loading.md) | Lazy-load heavy components + preload on hover/focus | recommended |
| [perf-transitions](rules/perf-transitions.md) | Defer expensive renders with useDeferredValue or startTransition | recommended |
| [perf-activity](rules/perf-activity.md) | React 19.2+: keep state/DOM of hidden UI with `<Activity>` | recommended |

### Data & Boundaries — "Data flows down, events flow up"

| Rule | Summary | Priority |
|------|---------|----------|
| [data-suspense-boundaries](rules/data-suspense-boundaries.md) | One loading boundary per region, so the rest of the page shows at once | recommended |
| [data-render-as-you-fetch](rules/data-render-as-you-fetch.md) | Start independent requests together; cache any Promise passed to `use` | recommended |

## Stack Hints

| Scenario | Vite SPA | Next.js App Router | React Router (framework mode) |
|----------|----------|-------------------|-------|
| Lazy loading | `React.lazy` + `Suspense` | `next/dynamic` | Routes split automatically; `React.lazy` inside a route |
| Data fetching | SWR / TanStack Query | Server Components | `loader` / `action` |

Rules marked with a React version apply from that version on: check the installed `react` before using the API.

## Framework API Guidance

Framework-specific APIs (routing, data loading, middleware, etc.) are out of scope. Look up the latest framework APIs in the official docs.

## Relationship with rime-js

Framework-agnostic JS/TS rules live in `rime-js`, including parallel requests (`async-parallel`) and barrel files (`module-no-barrels`). `perf-bundle-imports` adds the React side: hydration and third-party scripts.

## Recommended Tools

- **eslint-plugin-react-hooks** 7+, `recommended` preset — catches missing dependencies, `setState` in Effects, components defined in render, and refs read in render. It works without React Compiler.
- **react-doctor** — React code health check (if installed). Run it and cross-reference findings with these rules.
