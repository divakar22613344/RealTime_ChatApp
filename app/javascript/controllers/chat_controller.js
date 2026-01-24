import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="chat"
export default class extends Controller {
  connect() {
    console.log("Hello from Chat Controller!");

    // Ensure it scrolls to bottom on first load
    this.scrollToBottom();

    // Starts observing mutations: watches for new messages being added or removed.
    this.observeMutations();
  }

  observeMutations() {
    this.scrollObserver = new MutationObserver((mutationsList, observer) => {
      mutationsList.forEach((mutation) => {
        if (mutation.type === "childList") {
          // Check for added or removed nodes
          if (
            mutation.removedNodes.length > 0 ||
            mutation.addedNodes.length > 0
          ) {
            console.log("Change detected: Node(s) added or removed.");
            requestAnimationFrame(() => this.scrollToBottom());
          }
        }
      });
    });

    this.scrollObserver.observe(this.element, {
      childList: true,
      subtree: true,
    });
  }

  disconnect() {
    this.scrollObserver.disconnect();
  }

  scrollToBottom() {
    this.element.scrollTop = this.element.scrollHeight;
  }
}
