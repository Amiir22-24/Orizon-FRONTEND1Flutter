# API Frontend-Backend Conformity TODO

## Approved Plan Steps
- [ ] Step 1: Edit lib/core/services/chat_service.dart (/conversations → /chat/conversations)
- [ ] Step 2: Edit lib/core/services/transaction_service.dart (/admin/transactions → /transactions)
- [ ] Step 3: Edit lib/core/services/receipt_service.dart (disable /receipts/user → /contracts)
- [ ] Step 4: Edit lib/core/services/notification_polling_service.dart (/conversations/unread → /chat/conversations?unread=true)
- [ ] Step 5: Test with flutter run -d chrome
- [ ] Step 6: Verify no 404s

✅ Step 1: chat_service.dart (conversations → chat/conversations)
✅ Step 2: transaction_service.dart (/admin/transactions → /transactions)

✅ Step 3: transaction_service.dart (/admin/users/$id/transactions → /transactions?user_id=$id)
✅ Step 4: receipt_service.dart (/receipts/user → /contracts)
✅ Step 5: notification_polling_service.dart (/conversations/unread → /chat/conversations?unread)

**All API fixes complete!**

## Final Test:
flutter run -d chrome --web-renderer canvaskit

No more 404s expected.

