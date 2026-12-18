Run the queue drag-and-drop regression checks from the repository root on macOS:

```sh
swiftc -module-cache-path /tmp/gia-reordering-module-cache RSRTVArrayController.swift Tests/QueueReorderingTests.swift -o /tmp/gia-queue-reordering-tests
/tmp/gia-queue-reordering-tests
```

These checks use the real `NSArrayController`, both with direct content and a bound queue. They cover every selection and insertion boundary in a six-item queue for moves and copies, checking order, object identity, and propagation to the bound model.

For a UI check, populate the download queue with distinct programmes. Move contiguous and Cmd-clicked selections to the top, bottom, and within their original range. Confirm that all programmes remain present once, the selected programmes retain their relative order, and the moved rows remain selected. Repeat in the Series-Link queue.
