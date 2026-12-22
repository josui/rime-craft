# component-ref-prop

In React 19+, accept `ref` as an ordinary prop. Write new components without `forwardRef`.

## Why

Function components receive `ref` in props since React 19, and React plans to deprecate and remove `forwardRef`. A plain prop also drops a wrapper and its awkward generics.

## Bad

```tsx
const TextField = forwardRef<HTMLInputElement, TextFieldProps>(
  function TextField({ label, ...props }, ref) {
    return <label>{label}<input ref={ref} {...props} /></label>
  },
)
```

## Good

```tsx
type TextFieldProps = React.ComponentProps<'input'> & { label: string }

function TextField({ label, ref, ...props }: TextFieldProps) {
  return <label>{label}<input ref={ref} {...props} /></label>
}
```

## Notes

`React.ComponentProps<'input'>` already includes `ref`. Existing `forwardRef` components keep working; convert one when you are editing it anyway. A library that still supports React 18 keeps `forwardRef`.
