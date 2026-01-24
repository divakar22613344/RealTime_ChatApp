import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="attachments"
export default class extends Controller {
  static targets = ["input"];

  connect() {
    console.log("Hello from the attachments controller!");
  }

  clearAfterSubmit() {
    this.inputTarget.value = "";
  }
}
