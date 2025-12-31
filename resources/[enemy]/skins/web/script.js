const skinList = document.getElementById("skin-list");
const scrollBar = document.getElementById("scroll-bar");
const scrollBarContainer = document.getElementById("scroll-bar-container");

// Variável para controlar a categoria selecionada
let selectedCategory = "pistol";

// Array de skins (vai ser atualizado pelo backend)
let skins = [];

// Variável para o nome do resource
let resourceName = "skins"; // Altere para o nome do seu resource se for diferente

// Função para filtrar skins por categoria
function filterSkinsByCategory(category) {
  return skins.filter((skin) => skin.category === category);
}

// Renderiza as skins no painel
function renderSkins() {
  if (!skinList) {
    console.error("Elemento skin-list não encontrado!");
    return;
  }

  skinList.innerHTML = "";

  const filteredSkins = filterSkinsByCategory(selectedCategory);

  if (filteredSkins.length === 0) {
    skinList.innerHTML = '<div class="no-skins">Nenhuma skin disponível para esta categoria</div>';
    return;
  }

  filteredSkins.forEach((skin) => {
    const div = document.createElement("div");
    div.classList.add("skin-weapon");
    div.innerHTML = `
      <p class="weapon-name">${skin.name}</p>
      <div class="rarity-container">
        <p class="rarity ${skin.rarity?.toLowerCase() || 'common'}">${skin.rarity || 'COMMON'}</p>
      </div>
    `;
    skinList.appendChild(div);
  });

  addSkinSelection();
  updateScrollBar();
}

// Atualiza a barra de scroll customizada
function updateScrollBar() {
  if (!scrollBar || !scrollBarContainer || !skinList) return;

  const containerHeight = skinList.clientHeight;
  const contentHeight = skinList.scrollHeight;
  
  if (contentHeight <= containerHeight) {
    scrollBar.style.display = 'none';
    return;
  }
  
  scrollBar.style.display = 'block';
  const scrollBarHeight = (containerHeight / contentHeight) * scrollBarContainer.clientHeight;
  scrollBar.style.height = `${scrollBarHeight}px`;

  const scrollTop = skinList.scrollTop;
  const maxScrollTop = contentHeight - containerHeight;
  const scrollRatio = maxScrollTop > 0 ? scrollTop / maxScrollTop : 0;
  const maxBarTop = scrollBarContainer.clientHeight - scrollBarHeight;

  scrollBar.style.top = `${scrollRatio * maxBarTop}px`;
}

if (skinList) {
  skinList.addEventListener("scroll", updateScrollBar);
}

// Seleção de categoria (botões)
const gunButtons = document.querySelectorAll("#gun-type > div");

function selectButton(button) {
  gunButtons.forEach((btn) => btn.classList.remove("selected"));
  button.classList.add("selected");

  // Atualiza a categoria selecionada
  selectedCategory = button.id;

  renderSkins();
}

if (gunButtons.length > 0) {
  gunButtons.forEach((button) => {
    button.addEventListener("click", () => {
      selectButton(button);
    });
  });
}

// Função para selecionar uma skin
function addSkinSelection() {
  const skinItems = document.querySelectorAll(".skin-weapon");

  skinItems.forEach((item) => {
    item.addEventListener("click", () => {
      skinItems.forEach((i) => i.classList.remove("selected"));
      item.classList.add("selected");
    });
  });
}

// Recebe skins do backend
function receiveSkinsUpdate(skinsData) {
  
  if (skinsData && Array.isArray(skinsData.skins)) {
    skins = skinsData.skins;
    renderSkins();
  } else {
    console.error("Dados de skins inválidos:", skinsData);
    skins = [];
    renderSkins();
  }
}

// Eventos do NUI
window.addEventListener("message", (event) => {
  const data = event.data;

  if (!data || !data.action) return;


  switch(data.action) {
    case "skinsupdate":
      receiveSkinsUpdate(data);
      break;
    case "open":
      openPanel();
      break;
    case "close":
      closePanel();
      break;
  }
});

// Equipar skin selecionada
function equipSelectedItem() {
  const selectedSkin = document.querySelector(".skin-weapon.selected");

  if (selectedSkin) {
    const weaponName = selectedSkin.querySelector(".weapon-name").textContent;
    
    fetch(`https://${resourceName}/select_weapon`, {
      method: "POST",
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: JSON.stringify({ weaponName: weaponName })
    }).catch(error => {
    });
  } else {
  }
}

// Inicialização quando o DOM carregar
document.addEventListener("DOMContentLoaded", () => {

  // Seleciona a categoria inicial (pistol)
  const pistol = document.getElementById("pistol");
  if (pistol) selectButton(pistol);

  // Configura botão de equipar
  const equipButton = document.getElementById("button-equip");
  if (equipButton) {
    equipButton.addEventListener("click", equipSelectedItem);
  }

  // Configura botão de fechar
  const closeButton = document.getElementById("button-close");
  if (closeButton) {
    closeButton.addEventListener("click", closePanel);
  }
});

// Abrir/Fechar painel
function openPanel() {
  console.log("Abrindo painel de skins");
  document.body.style.display = "block";
}

function closePanel() {
  console.log("Fechando painel de skins");
  document.body.style.display = "none";
  
  fetch(`https://${resourceName}/close_panel`, {
    method: "POST",
    headers: {
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: JSON.stringify({})
  }).catch(error => {
    console.error("Erro ao fechar painel:", error);
  });
}

// Fechar com ESC
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape") {
    closePanel();
  }
});

// Redimensionar janela
window.addEventListener('resize', updateScrollBar);