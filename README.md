# Implementação Embarcada do Algoritmo Levenberg-Marquardt para Calibração de Robôs Industriais Usando SoC FPGA

Este repositório contém a implementação de co-design hardware/software para a calibração cinemática de robôs industriais utilizando o algoritmo de otimização **Levenberg-Marquardt** em uma plataforma **SoC FPGA**.

---

## 📋 Visão Geral do Projeto

A calibração cinemática busca minimizar o erro de posicionamento do efetuador final de manipuladores robóticos (como o **Fanuc LR Mate 200i**), ajustando os parâmetros geométricos reais do robô (convenção de Denavit-Hartenberg).

Para atingir alto desempenho e execução embarcada, o processamento foi particionado em duas camadas:
* **Hardware (PL - Programmable Logic):** Aceleração em VHDL do cálculo da cinemática direta, operações matriciais e funções trigonométricas (CORDIC) em ponto flutuante.
* **Software (PS - Processing System):** Execução do laço iterativo do algoritmo Levenberg-Marquardt em Python, gerenciando o controle da otimização e a comunicação via barramento AXI com o acelerador em hardware.

---

## 📁 Estrutura do Repositório

```text
├── Hardware32/       # Códigos-fonte em VHDL (.vhd) da lógica programável (PL) e interfaces AXI
├── Software32/       # Scripts Python (.py) e notebooks Jupyter (.ipynb) com o algoritmo LM
└── README.md         # Documentação principal do projeto
```

---

## 🛠️ Tecnologias e Ferramentas Utilizadas

* **Linguagens:** VHDL (Hardware) e Python (Software)
* **Plataforma Alvo:** SoC FPGA (Kria KR260 / Zynq)
* **Ambiente de Desenvolvimento Hardware:** AMD Xilinx Vivado
* **Ambiente de Execução Software:** PYNQ / Jupyter Notebook (`numpy`, `pynq`)
* **Validação Numérica:** GNU Octave / MATLAB

---

## 🚀 Como Executar

### 1. Hardware (FPGA)
1. Abra o **AMD Xilinx Vivado** e crie um novo projeto selecionando a placa alvo.
2. Adicione os arquivos `.vhd` localizados em `Hardware32/`.
3. Realize a síntese, implementação e gere os arquivos `.bit` (bitstream) e `.hwh` (hardware handoff).

### 2. Software (SoC / PYNQ)
1. Transfira os arquivos `.bit`, `.hwh` e o conteúdo da pasta `Software32/` para a placa SoC.
2. Abra o ambiente **Jupyter Notebook** na placa.
3. Execute o script/notebook principal para carregar o overlay no FPGA e rodar a calibração via Levenberg-Marquardt.


## 📊 Resultados e Arquitetura

### Arquitetura do Sistema (PS + PL)
![Arquitetura SoC FPGA](Resultados/DiagBlock_Teste_ILA.png)

### Convergência do Erro de Posicionamento (Levenberg-Marquardt)
![Gráfico de Erro de Calibração](Resultados/Comparacao.png)

---

## 👤 Autor

**Bienvenido Esono Mengue Ebang**  
Engenharia Eletrônica — Universidade de Brasília (UnB / FCTE)
