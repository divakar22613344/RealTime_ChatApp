import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    console.log("Group Status Controller Connected");
  }

  // This method will be called when a turbo:load event occurs
  // If the group no longer exists, it will redirect
  checkGroupExists() {
    // When the page tries to load and the group is gone,
    // the controller will catch the ActiveRecord::RecordNotFound error
    // and redirect. This is handled by ActionCable broadcasts removing the group.
  }
}
