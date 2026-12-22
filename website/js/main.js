
// main.js
// WhatsApp number
const WHATSAPP_NUMBER = "201060931756";
// 1. MOBILE MENU

function setupMenu() {
  const menuButton = document.querySelector("#menu-button");
  const mainNav = document.querySelector("#main-nav");

  menuButton.addEventListener("click", function () {
    if (mainNav.classList.contains("open")) {
      mainNav.classList.remove("open");
    } else {
      mainNav.classList.add("open");
    }
  });

  const links = mainNav.querySelectorAll("a");

  links.forEach(function (link) {
    link.addEventListener("click", function () {
      mainNav.classList.remove("open");
    });
  });
}
// 2. FAQ

function setupFaq() {
  const questions = document.querySelectorAll(".faq-question");

  questions.forEach(function (question) {
    question.addEventListener("click", function () {
      const item = question.closest(".faq-item");

      if (item.classList.contains("open")) {
        item.classList.remove("open");
      } else {
        item.classList.add("open");
      }
    });
  });
}
// 3. PENDING LINKS DIALOG

function setupPendingLinks() {
  const dialog = document.querySelector("#links-dialog");
  const closeButton = document.querySelector("#links-close");

  const links = document.querySelectorAll(".pending-link");

  links.forEach(function (link) {
    link.addEventListener("click", function (event) {
      event.preventDefault();
      dialog.showModal();
    });
  });

  closeButton.addEventListener("click", function () {
    dialog.close();
  });
}
// 4. CONTACT FORM

function showError(input, errorElement, message) {
  errorElement.textContent = message;

  if (message !== "") {
    input.classList.add("invalid");
  } else {
    input.classList.remove("invalid");
  }
}
// Check Name

function checkName(name) {
  if (name === "") {
    return "Please enter your name.";
  }

  if (name.length < 2) {
    return "Your name must be at least 2 characters.";
  }

  return "";
}
// Check Email

function checkEmail(email, input) {
  if (email === "") {
    return "Please enter your email.";
  }

  if (input.validity.typeMismatch || !email.includes(".")) {
    return "Please enter a valid email, like name@example.com.";
  }

  return "";
}
// Check Message

function checkMessage(message) {
  if (message === "") {
    return "Please write your message.";
  }

  if (message.length < 10) {
    return "Your message must be at least 10 characters.";
  }

  return "";
}
// Create WhatsApp Link

function buildWhatsAppLink(name, email, message) {
  const text =
    "Hello F!en team,\n\n" +
    "Name: " + name + "\n" +
    "Email: " + email + "\n\n" +
    message;

  const link =
    "https://wa.me/" +
    WHATSAPP_NUMBER +
    "?text=" +
    encodeURIComponent(text);

  return link;
}
// Contact Form Setup

function setupContactForm() {
  const form = document.querySelector("#contact-form");

  const nameInput = document.querySelector("#contact-name");
  const emailInput = document.querySelector("#contact-email");
  const messageInput = document.querySelector("#contact-message");

  const nameError = document.querySelector("#contact-name-error");
  const emailError = document.querySelector("#contact-email-error");
  const messageError = document.querySelector("#contact-message-error");
  // Validate Name

  function validateName() {
    const name = nameInput.value.trim();
    const error = checkName(name);

    showError(nameInput, nameError, error);

    return error === "";
  }
  // Validate Email

  function validateEmail() {
    const email = emailInput.value.trim();
    const error = checkEmail(email, emailInput);

    showError(emailInput, emailError, error);

    return error === "";
  }
  // Validate Message

  function validateMessage() {
    const message = messageInput.value.trim();
    const error = checkMessage(message);

    showError(messageInput, messageError, error);

    return error === "";
  }
  // Check fields when user leaves them

  nameInput.addEventListener("blur", validateName);
  emailInput.addEventListener("blur", validateEmail);
  messageInput.addEventListener("blur", validateMessage);
  // Submit Form

  form.addEventListener("submit", function (event) {
    event.preventDefault();

    const nameIsValid = validateName();
    const emailIsValid = validateEmail();
    const messageIsValid = validateMessage();

    if (
      nameIsValid === false ||
      emailIsValid === false ||
      messageIsValid === false
    ) {
      return;
    }

    const name = nameInput.value.trim();
    const email = emailInput.value.trim();
    const message = messageInput.value.trim();

    const whatsappLink = buildWhatsAppLink(name, email, message);

    window.open(whatsappLink, "_blank", "noopener");
  });
}
// START THE PAGE

setupMenu();
setupFaq();
setupPendingLinks();
setupContactForm();
