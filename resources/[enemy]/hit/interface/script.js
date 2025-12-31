window.addEventListener('message', function (event) {
    const data = event.data;
    const action = data['action'];
    if (action === 'hit') {
        let mouseX = data['mouseX'];
        let mouseY = data['mouseY'];
        let damage = data['damage'];
        let headshot = data['headshot']; // novo campo
        createDamageOnScreen(mouseX * window.innerWidth, mouseY * window.innerHeight, damage, headshot);
    }
});

function createDamageOnScreen(x, y, damage, headshot) {
    // Aleatoriza um pouco a posição do hit (espalhamento leve)
    let spreadX = randomDistributionDamage_xPos(x);
    let spreadY = randomDistributionDamage_yPos(y);

    var el = document.createElement('h4');
    el.textContent = toNegative(damage);

    // 🔥 NOVA LÓGICA: Se dano for 100, usa critDamage
    if (damage === 100) {
        el.classList.add('critDamage');
    } else if (headshot) {
        // Se for headshot mas não for 100 de dano, usa vermelho normal
        el.classList.add('redDamage');
    } else {
        // Dano normal de body shot
        el.classList.add('whiteDamage');
    }

    el.classList.add('boxDamage');
    el.style.left = spreadX + 'px';
    el.style.top = spreadY + 'px';
    el.style.position = 'absolute';

    document.body.appendChild(el);

    setTimeout(function () {
        document.body.removeChild(el);
    }, 1700);
}

function toNegative(damage) {
    return damage * -1;
}

function randomDistributionDamage_xPos(x) {
    const offset = 20; // sempre desloca pra direita da mira
    const spread = 5;  // leve variação horizontal
    return x + offset + Math.floor(Math.random() * spread - spread / 2);
}

function randomDistributionDamage_yPos(y) {
    const offset = 0;  // sem deslocamento vertical
    return y + offset;
}