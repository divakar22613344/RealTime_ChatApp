import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="group-chat"
export default class extends Controller {
  static values = {
    currentUserId: Number,
  };

  connect() {
    console.log("Hello from group chat controller!");
    this.alreadyRedirected = false;
    this.observeGroupUsers();
  }

  disconnect() {
    if (this.groupUsersObserver) {
      this.groupUsersObserver.disconnect();
    }
  }

  observeGroupUsers() {
    const targetNode = document.getElementById("group_users");
    if (!targetNode) return;

    const config = { childList: true, subtree: true };

    this.groupUsersObserver = new MutationObserver((mutationsList) => {
      if (this.alreadyRedirected) return;

      for (const mutation of mutationsList) {
        if (mutation.type === "childList" && mutation.removedNodes.length > 0) {
          const currentUserElement = document.getElementById(
            `group_user_${this.currentUserIdValue}`,
          );

          if (!currentUserElement) {
            // Set the flag right away
            this.alreadyRedirected = true;

            // Break the call stack to avoid multiple alerts
            alert("You have been removed from the group.");
            window.location.href = `/users/${this.currentUserIdValue}/contacts`;
            return;
          }
        }
      }
    });

    this.groupUsersObserver.observe(targetNode, config);
  }
}
