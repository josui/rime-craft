# effect-external-sync

Use an Effect to keep an external system (DOM API, third-party widget, subscription, timer) in sync with props and state. List every reactive value it reads.

## Why

The dependency array describes the code: it is the list of reactive values the Effect reads, and React re-syncs when one changes. An array that omits a value freezes it at the first render, so the external system silently drifts from the UI.

If both sides of the synchronization are React state, no Effect is needed: compute it (`effect-derive-state`) or do it in the handler (`effect-use-event-handler`).

## Bad

```tsx
function MapWidget({ center }: { center: LatLng }) {
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    const map = createMap(ref.current!)
    map.setView(center) // stays on the first center forever
    return () => map.remove()
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  return <div ref={ref} />
}
```

## Good

```tsx
// Two synchronizations, two Effects: the map lives as long as the component,
// the view follows center.
function MapWidget({ center }: { center: LatLng }) {
  const ref = useRef<HTMLDivElement>(null)
  const mapRef = useRef<MapInstance | null>(null)

  useEffect(() => {
    const map = createMap(ref.current!)
    mapRef.current = map
    return () => {
      map.remove()
      mapRef.current = null
    }
  }, [])

  useEffect(() => {
    mapRef.current?.setView(center)
  }, [center])

  return <div ref={ref} />
}
```

## Reading the latest value without re-syncing

When an Effect fires an event that needs the latest props or state, but a change in them should not restart the Effect, move that part into `useEffectEvent` (React 19.2+):

```tsx
function ChatRoom({ roomId, theme }: { roomId: string; theme: Theme }) {
  const onConnected = useEffectEvent(() => {
    showNotification('Connected!', theme)
  })

  useEffect(() => {
    const connection = createConnection(roomId)
    connection.on('connected', () => onConnected())
    connection.connect()
    return () => connection.disconnect()
  }, [roomId]) // a theme change does not reconnect
}
```

Call an Effect Event only from Effects in the same component, and leave it out of the dependency array. It is for logic that really is an event; a value the Effect should react to stays a dependency.

## Notes

Treat an `exhaustive-deps` error as a compile error. To drop a dependency, change the code so the Effect no longer reads it: move constants out of the component, create objects and functions inside the Effect, use a functional `setState`, split the Effect, or extract an Effect Event.

`[]` is correct when the Effect reads no reactive value. Return a cleanup that undoes the setup; Strict Mode runs setup → cleanup → setup in development to expose a missing one.
