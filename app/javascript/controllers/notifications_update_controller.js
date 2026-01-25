import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="notifications-update"
export default class extends Controller {
  connect() {
    console.log("Hello from notifications update!");
    this.setupObserver();
  }

  disconnect() {
    if (this.focusObserver) {
      this.focusObserver.disconnect();
    }
  }

  setupObserver() {
    this.focusObserver = new MutationObserver((mutationsList) => {
      for (const mutation of mutationsList) {
        if (
          mutation.type === "childList" &&
          (mutation.addedNodes.length > 0 || mutation.removedNodes.length > 0)
        ) {
          this.markAsRead();
        }
      }
    });

    this.focusObserver.observe(this.element, {
      childList: true,
      subtree: true,
    });
  }

  getFetchUrl() {
    const path = window.location.pathname.split("/").filter(Boolean);
    let fetchUrl = "";

    if (path[0] === "users") {
      const userId = parseInt(path[1]);
      fetchUrl = `${userId}/unread_notifications`;
    } else if (path[0] === "groups") {
      const groupId = parseInt(path[1]);
      fetchUrl = `${groupId}/unread_notifications`;
    }

    return fetchUrl;
  }

  markAsRead() {
    console.log("Messages have been read!");

    fetch(this.getFetchUrl(), {
      method: "GET",
      headers: {
        "Content-Type": "application/json",
        Accept: "text/vnd.turbo-stream.html",
        "X-CSRF-Token": this.getMetaValue("csrf-token"),
      },
    }).catch((error) => console.error("Error updating user:", error));
  }

  getMetaValue(name) {
    const element = document.head.querySelector(`meta[name="${name}"]`);
    return element?.getAttribute("content") || "";
  }
}
