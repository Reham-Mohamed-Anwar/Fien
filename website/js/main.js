// main.js
// General behaviour of the page: language switch, mobile menu, FAQ,
// "links pending" dialog and the contact form (validation + WhatsApp).

// ---------- Settings ----------
const WHATSAPP_NUMBER = "201060931756"; // official number: +201060931756

// The language currently shown ("en" or "ar")
let currentLanguage = "en";


// =====================================================
// 1) LANGUAGE (English / Arabic + RTL)
// =====================================================

// Returns the text for a key in the current language.
function getText(key) {
  return translations[currentLanguage][key];
}

// Replaces the text of every element that has data-i18n="key".
function applyTranslations() {
  const textElements = document.querySelectorAll("[data-i18n]");
  for (const element of textElements) {
    const text = getText(element.dataset.i18n);
    if (text !== undefined) {
      element.textContent = text;
    }
  }

  // Placeholders (inside inputs) and aria-labels need their own attribute
  const placeholderElements = document.querySelectorAll("[data-i18n-placeholder]");
  for (const element of placeholderElements) {
    element.placeholder = getText(element.dataset.i18nPlaceholder);
  }

  const ariaElements = document.querySelectorAll("[data-i18n-aria]");
  for (const element of ariaElements) {
    element.setAttribute("aria-label", getText(element.dataset.i18nAria));
  }
}

// Switches the whole page to "en" or "ar".
function setLanguage(language) {
  currentLanguage = language;

  // lang + dir on <html> make the browser flip the layout for Arabic (RTL)
  document.documentElement.lang = language;
  document.documentElement.dir = language === "ar" ? "rtl" : "ltr";

  applyTranslations();

  // Highlight the active language button
  const languageButtons = document.querySelectorAll(".lang-button");
  for (const button of languageButtons) {
    button.classList.toggle("active", button.dataset.lang === language);
  }

  // Remember the choice (try/catch: storage can be blocked in some browsers)
  try {
    localStorage.setItem("fienLanguage", language);
  } catch (error) {
    // not important, the page still works
  }

  // Other scripts (for example nearby.js) can listen to this event
  document.dispatchEvent(new CustomEvent("languagechange"));
}

function setupLanguageSwitch() {
  const languageButtons = document.querySelectorAll(".lang-button");
  for (const button of languageButtons) {
    button.addEventListener("click", function () {
      setLanguage(button.dataset.lang);
    });
  }

  // Use the saved language if there is one
  let savedLanguage = null;
  try {
    savedLanguage = localStorage.getItem("fienLanguage");
  } catch (error) {
    savedLanguage = null;
  }
  if (savedLanguage === "ar" || savedLanguage === "en") {
    setLanguage(savedLanguage);
  }
}


// =====================================================
// 2) MOBILE MENU
// =====================================================

function setupMenu() {
  const menuButton = document.querySelector("#menu-button");
  const mainNav = document.querySelector("#main-nav");

  // Open / close the menu with the burger button
  menuButton.addEventListener("click", function () {
    const isOpen = mainNav.classList.toggle("open");
    menuButton.setAttribute("aria-expanded", String(isOpen));
  });

  // Close the menu after choosing a link
  const navLinks = mainNav.querySelectorAll("a");
  for (const link of navLinks) {
    link.addEventListener("click", function () {
      mainNav.classList.remove("open");
      menuButton.setAttribute("aria-expanded", "false");
    });
  }
}


// =====================================================
// 3) FAQ (open / close answers)
// =====================================================

function setupFaq() {
  const questions = document.querySelectorAll(".faq-question");

  for (const question of questions) {
    question.addEventListener("click", function () {
      const item = question.closest(".faq-item");
      const isOpen = item.classList.toggle("open");
      question.setAttribute("aria-expanded", String(isOpen));
    });
  }
}


// =====================================================
// 4) "LINKS PENDING" DIALOG
// =====================================================

function setupPendingLinks() {
  const dialog = document.querySelector("#links-dialog");
  const closeButton = document.querySelector("#links-close");
  const pendingLinks = document.querySelectorAll("[data-pending]");

  for (const link of pendingLinks) {
    link.addEventListener("click", function (event) {
      event.preventDefault(); // do not jump anywhere
      dialog.showModal();
    });
  }

  closeButton.addEventListener("click", function () {
    dialog.close();
  });
}


// =====================================================
// 5) CONTACT FORM (validation + open WhatsApp)
// =====================================================

// Shows an error under a field, or clears it when message is empty.
function showFieldError(input, errorElement, message) {
  errorElement.textContent = message;
  input.classList.toggle("invalid", message !== "");
}

// Each check returns an error message, or "" when the value is fine.
function checkName(value) {
  if (value === "") {
    return getText("contact.errNameRequired");
  }
  if (value.length < 2) {
    return getText("contact.errNameShort");
  }
  return "";
}

function checkEmail(value, input) {
  if (value === "") {
    return getText("contact.errEmailRequired");
  }
  // input.validity.typeMismatch is the browser's own email check
  if (input.validity.typeMismatch || !value.includes(".")) {
    return getText("contact.errEmailInvalid");
  }
  return "";
}

function checkMessage(value) {
  if (value === "") {
    return getText("contact.errMessageRequired");
  }
  if (value.length < 10) {
    return getText("contact.errMessageShort");
  }
  return "";
}

// Builds the WhatsApp link with the prefilled text.
function buildWhatsAppLink(name, email, message) {
  const text =
    getText("contact.whatsappHello") + "\n\n" +
    getText("contact.name") + ": " + name + "\n" +
    getText("contact.email") + ": " + email + "\n\n" +
    message;

  // encodeURIComponent makes the text safe to put inside a URL
  return "https://wa.me/" + WHATSAPP_NUMBER + "?text=" + encodeURIComponent(text);
}

function setupContactForm() {
  const form = document.querySelector("#contact-form");
  const nameInput = document.querySelector("#contact-name");
  const emailInput = document.querySelector("#contact-email");
  const messageInput = document.querySelector("#contact-message");

  const nameError = document.querySelector("#contact-name-error");
  const emailError = document.querySelector("#contact-email-error");
  const messageError = document.querySelector("#contact-message-error");

  // Check one field and show its message
  function validateName() {
    const message = checkName(nameInput.value.trim());
    showFieldError(nameInput, nameError, message);
    return message === "";
  }

  function validateEmail() {
    const message = checkEmail(emailInput.value.trim(), emailInput);
    showFieldError(emailInput, emailError, message);
    return message === "";
  }

  function validateMessage() {
    const message = checkMessage(messageInput.value.trim());
    showFieldError(messageInput, messageError, message);
    return message === "";
  }

  // Re-check a field when the user leaves it
  nameInput.addEventListener("blur", validateName);
  emailInput.addEventListener("blur", validateEmail);
  messageInput.addEventListener("blur", validateMessage);

  form.addEventListener("submit", function (event) {
    event.preventDefault(); // we send the data ourselves

    // Run all checks (do not stop at the first one, so every error shows)
    const nameIsValid = validateName();
    const emailIsValid = validateEmail();
    const messageIsValid = validateMessage();

    if (!nameIsValid || !emailIsValid || !messageIsValid) {
      return; // stop: at least one field has an error
    }

    const link = buildWhatsAppLink(
      nameInput.value.trim(),
      emailInput.value.trim(),
      messageInput.value.trim()
    );
    window.open(link, "_blank", "noopener");
  });
}


// =====================================================
// START
// =====================================================

setupMenu();
setupFaq();
setupPendingLinks();
setupContactForm();
setupLanguageSwitch();
