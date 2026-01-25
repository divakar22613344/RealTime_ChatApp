import { Controller } from "@hotwired/stimulus";

// Connects to data-controller="attachments"
export default class extends Controller {
  static targets = ["input", "fileInput"];

  connect() {
    console.log("Hello from the attachments controller!");
  }

  clearAfterSubmit() {
    this.inputTarget.value = "";
  }

  // ATTACHMENT FUNCTIONS
  createPreviewFiles() {
    // clear the div attachments-container
    document.getElementById("attachments-container").innerHTML = "";

    const files = this.fileInputTarget.files;

    for (let i = 0; i < files.length; i++) {
      let file = this.fileInputTarget.files[i];

      const reader = new FileReader();
      reader.readAsDataURL(file);

      reader.onload = () => {
        this.createSpecificTypeFile(file, reader.result);
      };
    }
  }

  createSpecificTypeFile(file, dataUrl) {
    let element;
    const imageTypes = ["image/jpeg", "image/jpg", "image/png", "image/gif"];
    const videoTypes = ["video/mp4", "video/quicktime"];
    const audioTypes = ["audio/mp3", "audio/mpeg"];

    if (imageTypes.includes(file.type)) {
      element = this.createImageFile(this.removePreview, dataUrl);
    } else if (videoTypes.includes(file.type)) {
      element = this.createIconFile(this.removePreview, "fa-file-video");
    } else if (audioTypes.includes(file.type)) {
      element = this.createIconFile(this.removePreview, "fa-file-audio");
    } else {
      element = this.createIconFile(this.removePreview, "fa-file");
    }
    // to set data-filename="photoxxx.jpeg"
    element.dataset.filename = file.name;
    element.classList = "attachment-preview";
    // add created element to into the attachments container
    document.getElementById("attachments-container").appendChild(element);
  }

  removePreview = (event) => {
    const elementToDel = event.target.closest("[data-filename]");
    const filenameToRemove = elementToDel?.dataset.filename;

    if (!filenameToRemove) return;

    const filesArray = Array.from(this.fileInputTarget.files);
    const updatedFiles = filesArray.filter(
      (file) => file.name !== filenameToRemove,
    );

    const dataTransfer = new DataTransfer();
    updatedFiles.forEach((file) => dataTransfer.items.add(file));

    // Remove the preview element from the DOM
    elementToDel.remove();

    // Update the file input
    this.fileInputTarget.files = dataTransfer.files;
  };

  // Clear attachments after we've submited the data
  clearAfterSubmitAttachmentAndInput() {
    document.getElementById("attachments-container").innerHTML = "";

    let fileInput = document.getElementById("set_attachments");
    fileInput.value = "";

    console.log("fileInput.files =", fileInput.files);

    // Resetting Imput Form
    console.log("resetting form");
    this.inputTarget.value = "";
  }

  createImageFile(removeAttachedFile, dataUrl) {
    let elementDiv, imageDiv, iconDelDiv, iconDelete;
    elementDiv = document.createElement("div");
    imageDiv = document.createElement("div");
    imageDiv.classList.add("button-delete");

    const image = document.createElement("img");
    image.src = dataUrl;
    image.classList = "image-preview";
    imageDiv.appendChild(image);
    elementDiv.appendChild(imageDiv);
    iconDelDiv = document.createElement("div");
    iconDelDiv.classList.add("icon-delete");
    // Create icon delete
    iconDelete = document.createElement("i");
    iconDelete.classList.add("fa-solid", "fa-xmark", "icon-xmark");
    iconDelDiv.appendChild(iconDelete);
    elementDiv.appendChild(iconDelDiv);
    // Set event listener on click, to remove the preview file
    elementDiv.addEventListener("click", removeAttachedFile);
    return elementDiv;
  }

  createIconFile(removeAttachedFile, iconName) {
    let elementDiv, iconDiv, iconDelDiv, iconDelete;
    elementDiv = document.createElement("div");
    iconDiv = document.createElement("div");
    iconDiv.classList.add("button-delete");
    let icon = document.createElement("i");
    icon.classList.add("fa-solid", iconName, "icon-preview");

    iconDiv.appendChild(icon);
    elementDiv.appendChild(iconDiv);
    iconDelDiv = document.createElement("div");
    iconDelDiv.classList.add("icon-delete");

    // Create icon delete
    iconDelete = document.createElement("i");
    iconDelete.classList.add("fa-solid", "fa-xmark", "icon-xmark");
    iconDelDiv.appendChild(iconDelete);
    elementDiv.appendChild(iconDelDiv);
    // Set event listener on click, to remove the preview file
    elementDiv.addEventListener("click", removeAttachedFile);
    return elementDiv;
  }
}
