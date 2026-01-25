import consumer from "channels/consumer";

let inactivityTimer;
// User will be marked offline after 30 seconds of inactivity
const INACTIVITY_TIMEOUT = 1 * 30 * 1000;

// These events indicate that the user is active (and should stay online)
const INACTIVITY_EVENTS = ["click", "touchstart", "focus"];

let subscription;

// Function to subscribe to the UserModeChannel via Action Cable
function subscribeToUserModeChannel() {
  // Remove any previous subscription to avoid duplicates
  if (subscription) {
    consumer.subscriptions.remove(subscription);
  }

  subscription = consumer.subscriptions.create(
    { channel: "UserModeChannel" },
    {
      // Called when the WebSocket connection is established
      connected() {
        console.log("✅ Connected to UserModeChannel!");

        // Start listening for user activity
        this.startUserInactivityWatcher();

        // Let the server know the user is online
        this.perform("online");
      },
      // Called when the WebSocket connection is closed
      disconnected() {
        console.log("❌ Disconnected from UserModeChannel!");

        // Inform the server that the user is offline
        this.perform("offline");

        // Stop listening for activity (cleanup)
        this.stopUserInactivityWatcher();
      },
      // Resets the inactivity timer (called on any user activity)
      resetInactivityTimer() {
        // Clear the previous timer
        clearTimeout(inactivityTimer);

        // Send 'online' to the server to indicate activity
        this.perform("online");

        // Set a new timer to go 'offline' after 1 minute of no activity
        inactivityTimer = setTimeout(() => {
          this.perform("offline");
        }, INACTIVITY_TIMEOUT);
      },
      // Set up event listeners to track user activity and keep them online
      startUserInactivityWatcher() {
        // Bind `resetInactivityTimer` to `this` so it works inside event listeners
        this._boundReset = () => this.resetInactivityTimer();

        // Add event listeners for user activity
        INACTIVITY_EVENTS.forEach((event) =>
          window.addEventListener(event, this._boundReset),
        );

        // Immediately trigger the first "online" ping + timeout setup
        this.resetInactivityTimer();
      },
      // Remove event listeners and clear the inactivity timer
      stopUserInactivityWatcher() {
        INACTIVITY_EVENTS.forEach((event) =>
          window.removeEventListener(event, this._boundReset),
        );

        clearTimeout(inactivityTimer);
      },
    },
  );
}

// Automatically subscribe when the page loads (Turbo navigation support)
// Assumes you have: <body data-current-user="<%= current_user.present? %>">
document.addEventListener("turbo:load", () => {
  const userSignedIn = document.body.dataset.currentUser === "true";

  if (userSignedIn) {
    // Subscribe to UserModeChannel if user is signed in
    subscribeToUserModeChannel();
  } else {
    // If user is logged out and a subscription exists, remove it
    if (subscription) {
      consumer.subscriptions.remove(subscription);
      console.log("👋 Disconnected UserModeChannel (user signed out)");
    }
  }
});
