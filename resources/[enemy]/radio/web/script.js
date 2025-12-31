const maxDigits = 3;
const inputs = document.querySelectorAll(
  "#frequency-input, #private-radio-input"
);
const radioContainer = document.getElementById("radio-container");
const modalContainer = document.getElementById("modal-container");
const privateRadioButton = document.getElementById("private-radio-button");
const createRadioButton = document.getElementById("create-radio");

inputs.forEach((input) => {
  input.addEventListener("input", () => {
    if (input.value.length > maxDigits) {
      input.value = input.value.slice(0, maxDigits);
    }
  });
});

privateRadioButton.addEventListener("click", () => {
  radioContainer.classList.remove("active");
  modalContainer.classList.add("active");
});

createRadioButton.addEventListener("click", () => {
  modalContainer.classList.remove("active");
  radioContainer.classList.add("active");
});

function desconectar() {
  fetch(`https://${GetParentResourceName()}/disconnect`, {
    method: "POST",
    body: JSON.stringify({}),
  });
}

function conectar() {
  const frequencyInput = document.getElementById("frequency-input");
  const frequency = String(frequencyInput.value); // garante string

  if (frequency) {
    fetch(`https://${GetParentResourceName()}/connect`, {
      method: "POST",
      body: JSON.stringify({ frequency: frequency }), // força string
    });
  } else {
    console.log("Por favor, digite uma frequência válida");
  }
}

function criarRadioPrivada() {
  const privateRadioInput = document.getElementById("private-radio-input");
  const frequency = String(privateRadioInput.value); // garante string

  if (frequency) {
    fetch(`https://${GetParentResourceName()}/frequency`, {
      method: "POST",
      body: JSON.stringify({ frequency: frequency }), // força string
    });
  } else {
    console.log("Por favor, digite uma frequência válida para a rádio privada");
  }
}

document.getElementById("connect").addEventListener("click", conectar);
document.getElementById("disconnect").addEventListener("click", desconectar);
document
  .getElementById("create-radio")
  .addEventListener("click", criarRadioPrivada);

function handleMessage(event) {
  const data = event.data;

  if (data.action === "open") {
    document.body.style.display = "flex";
  } else if (data.action === "close") {
    document.body.style.display = "none";
  }
}

window.addEventListener("message", handleMessage);

document.addEventListener("keydown", function (event) {
  if (event.key === "Escape") {
    document.body.style.display = "none";

    fetch(`https://${GetParentResourceName()}/close_panel`, {
      method: "POST",
      body: JSON.stringify({}),
    });
  }
});
