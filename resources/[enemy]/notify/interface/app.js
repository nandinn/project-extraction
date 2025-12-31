class MessageListener {
  constructor() {
    this.eventHandlers = {};
    window.addEventListener("message", (event) => {
      if (!event?.data?.action) return;
      this.eventHandlers[event.data.action]?.(event.data);
    });
  }

  addHandler(actionName, func) {
    this.eventHandlers[actionName] = func;
  }
}

const messageListener = new MessageListener();

const createNotification = (data) => {
  const typeNotify = data.type || "verde";
  const id = data?.customId || `notify-${typeNotify}-${Date.now()}`;
  const timer = data.timer || 5000;
  
  const notifyTexts = {
    verde: "Sucesso",
    vermelho: "Negado",
    amarelo: "Aviso",
    azul: "Info",
  };

  // Mapear cores do hexágono por tipo
  const hexColors = {
    verde: "#e80664ff",
    vermelho: "#e80664ff",
    amarelo: "#e80664ff",
    azul: "#e80664ff",
  };

  const hexColor = hexColors[typeNotify] || "#E80638";

const notifyHtml = `
  <div id="${id}" class="notify-container">
    <div class="icon-container" id="icon-container-${id}">
      <div class="back-all">
        <!-- Stroke fixo (por baixo) -->
        <svg id="outline-type-fixed-${id}" xmlns="http://www.w3.org/2000/svg" width="50" height="45" viewBox="0 0 50 45" fill="none">
          <path
            d="M10.4572 5.31053C11.8863 2.83551 14.5274 1.31053 17.3854 1.31053L32.6146 1.31127C35.4726 1.31127 38.1135 2.83576 39.5425 5.31087L47.1573 18.5C48.5863 20.9752 48.5866 24.0252 47.1575 26.5004L39.5431 39.6888C38.1141 42.164 35.473 43.6887 32.6149 43.6888L17.3854 43.6894C14.5273 43.6894 11.886 42.1642 10.4569 39.689L2.84218 26.4998C1.41325 24.0247 1.41347 20.9754 2.84241 18.5002L10.4572 5.31053Z"
            stroke="${hexColor}" 
            stroke-opacity="0.10"
            stroke-width="2"
            fill="none"
          />
        </svg>
        
        <!-- Stroke animado (por cima) -->
        <svg id="outline-type-${id}" xmlns="http://www.w3.org/2000/svg" width="50" height="45" viewBox="0 0 50 45" fill="none">
          <path
            id="outline-path-${id}"
            d="M10.4572 5.31053C11.8863 2.83551 14.5274 1.31053 17.3854 1.31053L32.6146 1.31127C35.4726 1.31127 38.1135 2.83576 39.5425 5.31087L47.1573 18.5C48.5863 20.9752 48.5866 24.0252 47.1575 26.5004L39.5431 39.6888C38.1141 42.164 35.473 43.6887 32.6149 43.6888L17.3854 43.6894C14.5273 43.6894 11.886 42.1642 10.4569 39.689L2.84218 26.4998C1.41325 24.0247 1.41347 20.9754 2.84241 18.5002L10.4572 5.31053Z"
            stroke="${hexColor}" 
            stroke-width="2"
            fill="none"
          />
        </svg>

        <img id="background-type" src="files/frame-${typeNotify}.svg">
      </div>
    </div>
    <p class="notify-type">${notifyTexts[typeNotify] || "Notificação"}</p>
    <p class="notify-message">${data.message}</p>
  </div>
`;

  $("#align-notifys").append(notifyHtml);
  const element = `#${id}`;

  // Iniciar animação da borda após um pequeno delay
  setTimeout(() => {
    const outlinePath = document.getElementById(`outline-path-${id}`);
    if (outlinePath) {
      // Calcular o comprimento total do path
      const pathLength = outlinePath.getTotalLength();
      
      // Configurar stroke-dasharray e começar com offset 0 (borda cheia)
      outlinePath.style.strokeDasharray = pathLength;
      outlinePath.style.strokeDashoffset = '0';
      
      // Animar para o comprimento total (borda desaparece)
      requestAnimationFrame(() => {
        outlinePath.style.transition = `stroke-dashoffset ${timer}ms linear`;
        outlinePath.style.strokeDashoffset = pathLength;
      });
    }
  }, 100);

  // Som
  let soundFile = "";
  switch (typeNotify) {
    case "verde": soundFile = "sounds/success-563e0735.ogg"; break;
    case "vermelho": soundFile = "sounds/error-b723f2b0.ogg"; break;
    case "amarelo": soundFile = "sounds/warning-375g0915.ogg"; break;
    case "azul": soundFile = "sounds/info.ogg"; break;
  }
  if (soundFile) {
    const audio = new Audio(soundFile);
    audio.volume = typeNotify === "amarelo" ? 0.1 : 0.3;
    audio.play().catch(err => console.warn("Erro ao tocar áudio:", err));
  }

  // Entrada: sobe do baixo para a posição normal
  anime({
    targets: element,
    translateY: [50, 0],
    opacity: [0, 1],
    duration: 750,
    easing: 'easeOutExpo'
  });

  // Saída: desce, remove e anima o reposicionamento
  setTimeout(() => {
    if (!$(element).length) return;

    // Pega todas as notificações atuais
    const siblings = $("#align-notifys .notify-container").not(element);

    // Desce e some a notify atual
    anime({
      targets: element,
      translateY: 50,
      opacity: 0,
      duration: 750,
      easing: 'easeInExpo',
      complete: () => $(element).remove()
    });

    // Agora anima as outras notificações para se centralizarem suavemente
    siblings.each((index, el) => {
      anime({
        targets: el,
        translateX: 0,   // Força reposicionamento horizontal
        duration: 400,
        easing: 'easeOutExpo'
      });
    });

  }, timer);
};

messageListener.addHandler("Notify", createNotification);