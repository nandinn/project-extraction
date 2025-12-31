window.addEventListener('message', function(event) {
    const data = event.data;
    
    if (data.type === 'showTelagem') {
        const overlay = document.getElementById('telagem-overlay');
        
        if (data.show) {
            overlay.classList.remove('telagem-hidden');
            // Adicionar efeito sonoro de alerta
            playAlertSound();
        } else {
            overlay.classList.add('telagem-hidden');
        }
    }
});

// Função para tocar som de alerta
function playAlertSound() {
    // Criar um beep de alerta usando Web Audio API
    try {
        const audioContext = new (window.AudioContext || window.webkitAudioContext)();
        const oscillator = audioContext.createOscillator();
        const gainNode = audioContext.createGain();
        
        oscillator.connect(gainNode);
        gainNode.connect(audioContext.destination);
        
        oscillator.frequency.setValueAtTime(800, audioContext.currentTime);
        oscillator.type = 'sine';
        
        gainNode.gain.setValueAtTime(0.3, audioContext.currentTime);
        gainNode.gain.exponentialRampToValueAtTime(0.01, audioContext.currentTime + 0.5);
        
        oscillator.start(audioContext.currentTime);
        oscillator.stop(audioContext.currentTime + 0.5);
    } catch (e) {
        console.log('Não foi possível reproduzir o som de alerta');
    }
}

// Função para abrir Discord (simulada)
function openDiscord() {
    // Esta função pode ser expandida para abrir o Discord real
    // Por enquanto, apenas mostra uma mensagem
    console.log('Tentando abrir Discord...');
    
    // Você pode adicionar aqui a lógica para abrir o Discord
    // ou enviar uma mensagem para o cliente Lua
    fetch(`https://${GetParentResourceName()}/openDiscord`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({})
    });
}

// Prevenir todas as interações do usuário
document.addEventListener('contextmenu', function(e) {
    e.preventDefault();
});

document.addEventListener('keydown', function(e) {
    // Bloquear todas as teclas importantes
    if (e.key === 'F12' || 
        e.key === 'F11' ||
        e.key === 'F5' ||
        (e.ctrlKey && e.shiftKey && e.key === 'I') ||
        (e.ctrlKey && e.key === 'u') ||
        (e.ctrlKey && e.key === 'r') ||
        (e.altKey && e.key === 'F4')) {
        e.preventDefault();
        return false;
    }
});

// Prevenir seleção de texto
document.addEventListener('selectstart', function(e) {
    e.preventDefault();
});

// Prevenir arrastar elementos
document.addEventListener('dragstart', function(e) {
    e.preventDefault();
});