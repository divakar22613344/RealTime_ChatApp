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
            let shouldScroll = this.isAtBottom(); // Check if user is at the bottom before new messages arrive

            if (shouldScroll) {
              requestAnimationFrame(() => this.scrollToBottom());
            }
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

  // Add event listener for user scrolling
  scrollListener() {
    this.element.addEventListener(
      "scroll",
      () => {
        this.userAtBottom = this.isAtBottom();
      },
      { once: true },
    );
  }

  // Check if the user is at the bottom (allow small margin)
  isAtBottom() {
    if (!this.element) return false;
    let distanceFromBottom =
      this.element.scrollHeight -
      this.element.scrollTop -
      this.element.clientHeight;
    return distanceFromBottom <= 200;
  }

  scrollToBottom() {
    this.element.scrollTop = this.element.scrollHeight;
  }
}
