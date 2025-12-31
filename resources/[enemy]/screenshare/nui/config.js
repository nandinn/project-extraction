const CONFIG = {
    DISCORD_LINK: "https://discord.gg/zUMCXKmRqH",
    
    // Configurações opcionais
    TIMER_WARNING_MINUTES: 0, // Mudar cor do timer quando restam X minutos
    TIMER_CRITICAL_SECONDS: 0, // Piscar timer quando restam X segundos
    
    // Mensagens customizáveis
    MESSAGES: {
        TIMER_LABEL_NORMAL: "Para abrir um ticket",
        TIMER_LABEL_EXPIRED: "TEMPO ESGOTADO - VOCÊ SERÁ BANIDO",
        INSTRUCTION_TEXT: "Abra um ticket em nosso discord e envie print da sua tela",
        ALERT_TEXT: "Caso você desconecte do servidor você será banido",
        BUTTON_TEXT: "Abrir discord"
    },
    
    // Cores do timer (opcional)
    TIMER_COLORS: {
        NORMAL: "#ffffff",
        WARNING: "#ffffff", 
        CRITICAL: "#ffffff"
    }
};

// Não altere esta linha - ela torna a configuração disponível globalmente
window.TELAGEM_CONFIG = CONFIG;