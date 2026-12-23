# ⚔️🐺 The Legend of Paysandu — Jogo Estilo Zelda em Assembly RISC-V

<p align="center">
  <img src="https://img.shields.io/badge/Arquitetura-RISC--V%20(RV32IM)-blue?style=for-the-badge" alt="RISC-V RV32IM" />
  <img src="https://img.shields.io/badge/Linguagem-Assembly-red?style=for-the-badge" alt="Assembly" />
  <img src="https://img.shields.io/badge/Simulador-FPGRARS%20%7C%20RARS-green?style=for-the-badge" alt="FPGRARS / RARS" />
  <img src="https://img.shields.io/badge/UnB-ISC%202025.2-003366?style=for-the-badge" alt="UnB ISC" />
</p>

<p align="center">
  <img src="assets/menu.png" alt="Menu Principal - The Legend of Paysandu" width="480" />
</p>

**The Legend of Paysandu** é um jogo de ação e aventura 2D desenvolvido inteiramente em **Assembly RISC-V (32 bits)**. Inspirado no clássico *The Legend of Zelda* (NES, 1986), o projeto traz uma releitura temática baseada no tradicional clássico paraense **Re-Pa (Paysandu vs. Remo)** — combinando exploração, segredos, coleta de equipamento, combate em tempo real, renderização gráfica com *double buffering* e trilha sonora assíncrona.

Projeto desenvolvido para a disciplina de **Introdução aos Sistemas Computacionais (ISC)** do Departamento de Ciência da Computação da **Universidade de Brasília (UnB)**.

---

## 📸 Screenshots

| Caverna Secreta (Espada) | Fase 1 — Combate na Rua |
| :---: | :---: |
| <img src="assets/caverna.png" alt="Caverna da Espada" width="380" /> | <img src="assets/combate_rua.png" alt="Combate na Rua" width="380" /> |

| Fase 2 — Confronto Final (Re-Pa) | Tela de Vitória |
| :---: | :---: |
| <img src="assets/boss_final.png" alt="Confronto Final no Estádio" width="380" /> | <img src="assets/vitoria.png" alt="Tela de Vitória" width="380" /> |

---

## 🎮 Gameplay e Progressão

O jogo é estruturado em múltiplos cenários interconectados por zonas de transição, exigindo exploração e combate para avançar:

1. **Menu Inicial**: Tela título com o escudo do Paysandu e música tema tocando em tempo real.
2. **Fase 0 — Estádio Inicial & Passagem Secreta**:
   - O jogador inicia no gramado com o acesso inferior bloqueado.
   - Ao interagir (`E`) próximo ao centro do campo, o jogador encontra a bola oculta e **destrava uma passagem secreta** ao sul do estádio.
3. **Caverna Secreta (*"It's dangerous to go alone!"*)**:
   - Acessada pela passagem secreta da Fase 0, esconde uma **espada lendária**.
   - Coletar a espada (`E`) **dobra permanentemente o dano de ataque** do jogador para os combates seguintes.
4. **Fase 1 — A Rua**:
   - Travessia guardada por um inimigo patrulheiro com movimentação horizontal que **dispara projéteis verticais** periodicamente.
   - A saída para o estádio final só é liberada após derrotar o adversário.
5. **Fase 2 — Estádio Final (Clássico Re-Pa)**:
   - Batalha decisiva contra o rival azulino equipado com **algoritmo de perseguição em dois eixos** (horizontal e vertical) e ataque corpo a corpo de alto dano.
   - Vencer o confronto leva à tela de **Vitória** com o mascote Lobo; perder toda a vida exibe a tela de **Game Over**, ambos permitindo reiniciar a partida.

---

## 🕹️ Controles

| Tecla | Ação |
| :---: | :--- |
| `Espaço` | Iniciar o jogo no Menu Principal |
| `W` | Mover para cima |
| `A` | Mover para a esquerda |
| `S` | Mover para baixo |
| `D` | Mover para a direita |
| `E` | Atacar inimigos / Interagir e coletar itens (bola e espada) |
| `Enter` | Reiniciar o jogo nas telas de *Vitória* ou *Game Over* |

> **Dica:** Certifique-se de que o teclado está com **Caps Lock desligado** (letras minúsculas `w`, `a`, `s`, `d`, `e`), pois a leitura via MMIO compara os códigos ASCII exatos.

---

## ⚙️ Arquitetura e Destaques Técnicos

Implementar um jogo interativo em tempo real diretamente em Assembly RISC-V exigiu soluções de baixo nível para gráficos, entrada e áudio:

- **Renderização Gráfica & Double Buffering (`320x240`, 8-bit RGB)**:
  - Utiliza os dois buffers de vídeo mapeados em memória nos endereços `0xFF000000` (Frame 0) e `0xFF100000` (Frame 1).
  - A rotina `PRINT` copia blocos de 4 pixels por instrução (`lw`/`sw` de 32 bits) e alterna o registrador de exibição (`0xFF200604`) via operação `XOR`, eliminando *flickering* durante a movimentação.
  - A limpeza seletiva de rastros utiliza registradores de posição anterior (`SAVE_POSI`, `SAVE_INIMIGO_TIRO`, `SAVE_BALA`, `SAVE_INIMIGO_SEGUE`).
- **Entrada Não-Bloqueante (Memory-Mapped I/O)**:
  - Leitura direta do teclado via polling nos endereços `0xFF200000` (bit de status de tecla disponível) e `0xFF200004` (valor ASCII da tecla), permitindo que inimigos, projéteis e música continuem rodando mesmo sem input do jogador.
- **Áudio Assíncrono em Background + Efeitos Sonoros**:
  - A rotina `TOCA_MUSICA` combina `ecall 30` (*System Time* em milissegundos) com `ecall 31` (*MIDI Out* assíncrono) para controlar o *delta time* de uma partitura de 64 notas **sem travar o game loop**.
  - Efeitos sonoros dedicados via MIDI (`ecall 31` e `ecall 32`) para coleta de itens (`SOM_MOEDA`), vitória (`SOM_VITORIA`) e derrota (`SOM_MORTE`).
- **Colisão AABB e Máquina de Estados**:
  - Sistema de *hitboxes* retangulares com verificação nos eixos X e Y para ataques corpo a corpo, impacto de projéteis, coleta de itens e gatilhos de portas entre fases (`FASE_STATE`).

---

## 🚀 Como Executar

O repositório já inclui os dois simuladores compatíveis prontos para uso: **FPGRARS** (recomendado pela alta performance) e **RARS Customizado (UnB)**.

### Opção 1: Usando o FPGRARS (Recomendado — Mais Rápido)

O **FPGRARS** abre automaticamente a janela gráfica `320x240` com suporte a MMIO e áudio MIDI, sem precisar configurar ferramentas manualmente.

- **No Windows** (executável já incluso no repositório):
  ```powershell
  .\fpgrars-x86_64-pc-windows-gnu.exe jogo_com_musica_v2_CORRIGIDO.s
  ```
- **No Linux / macOS**:
  Baixe o binário do [FPGRARS](https://github.com/LeoRiether/FPGRARS/releases) para seu sistema e execute na raiz do projeto:
  ```bash
  ./fpgrars jogo_com_musica_v2_CORRIGIDO.s
  ```

### Opção 2: Usando o RARS Customizado (`Rars16_Custom1.jar`)

Requer **Java (JRE/JDK 8+)** instalado.

1. Na raiz do repositório, inicie o simulador:
   ```bash
   java -jar Rars16_Custom1.jar
   ```
2. Abra o arquivo principal do jogo: `File` → `Open` → selecione **`jogo_com_musica_v2_CORRIGIDO.s`**.
3. Configure a tela gráfica em `Tools` → **`Bitmap Display`**:
   - *Unit Width / Height in Pixels*: `1` e `1`
   - *Display Width / Height in Pixels*: `320` e `240`
   - *Base address for display*: `0xFF000000` (gp / heap / MMIO conforme opção `0xFF000000`)
   - Clique em **`Connect to Program`**.
4. Configure o teclado em `Tools` → **`Keyboard and Display MMIO Simulator`**:
   - Clique em **`Connect to Program`** (você digitará os comandos na caixa inferior *KEYBOARD* desta janela).
5. Monte o código em `Run` → **`Assemble`** (`F3`) e inicie o jogo em **`Go`** (`F5`).

---

## 📁 Estrutura do Repositório

```text
Assembly-RISCV/
├── jogo_com_musica_v2_CORRIGIDO.s     # Código-fonte principal completo do jogo
├── imagens/                           # Sprites e mapas convertidos para arrays .data (320x240 e 16x16)
│   ├── menupsc.data                   # Tela de menu principal
│   ├── estadiomapa1fechado.data       # Fase 0 (passagem secreta fechada)
│   ├── estadiomapa1.1.data            # Fase 0 (passagem secreta aberta)
│   ├── loja_caverna.data              # Caverna secreta com a espada
│   ├── loja_caverna_sem_espada.data   # Caverna secreta após coletar a espada
│   ├── rua.data                       # Cenário da Fase 1 (Rua)
│   ├── estadiomapa2.data              # Cenário da Fase 2 (Estádio Final)
│   ├── personagem.2.data              # Sprite do jogador (Paysandu)
│   ├── inimigo1.data                  # Sprite do inimigo atirador (Fase 1)
│   ├── bala.data                      # Sprite do projétil inimigo
│   ├── inimigoremo.data               # Sprite do chefe perseguidor (Fase 2)
│   ├── ataque_remo.data               # Sprite de animação de ataque do chefe
│   ├── vitoria.data                   # Tela final de vitória
│   └── game_over.data                 # Tela de Game Over
├── assets/                            # Capturas de tela em PNG para documentação
├── musica.s / musica.data             # Módulo e protótipo da trilha sonora MIDI
├── SYSTEMv24.s / MACROSv24.s          # Bibliotecas de sistema/macros da disciplina ISC (UnB)
├── fpgrars-x86_64-pc-windows-gnu.exe  # Simulador FPGRARS para Windows
├── Rars16_Custom1.jar                 # Simulador RARS customizado (multiplataforma via Java)
└── Projeto ISC - 2025.2 - Google Docs.pdf # Relatório acadêmico do projeto
```

---

## 👥 Autores

Projeto desenvolvido por estudantes de **Ciência da Computação — Universidade de Brasília (UnB)**:

- **Antônio Fagundes Rodrigues de Souza**
- **Henrique Puttini de Almeida**
- **João Victor Martins Pereira** — [@perasjoao](https://github.com/perasjoao)
