# SmartCare app: notes for coding agents
- Features live in lib/features/<name>/{data,presentation}; state is flutter_bloc.
- `orders` flow: `order/` creates, `Orders/` lists and shows details, `payment/` pays.
- Tokens: only core/api/token_refresher.dart refreshes them.
- Card payment is confirmed by the backend webhook; never trust the Stripe sheet alone.
- UI strings: add Arabic to core/app_strings.dart, render with `TrText` or `.tr`.
- Colors: take them from Theme.of(context) so dark mode works.
- Cart checkout is features/order/presentation/views/checkout_screen.dart; the older order/ screens are legacy.
