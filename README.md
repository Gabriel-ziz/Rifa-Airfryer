# Rifa da Air Fryer • 3º Ano da Escola Estadual Augusto de Lima

Landing page profissional, moderna e responsiva desenvolvida especialmente para a rifa beneficente organizada pelos alunos do 3º ano da **Escola Estadual Augusto de Lima**, inspirada na identidade visual de grandes marcas esportivas globais como Nike e Adidas (design minimalista, contrastes puros, tipografia elegante e foco em experiência do usuário).

---

## 🌟 Principais Recursos

### 1. Experiência do Comprador (Landing Page Pública - `index.html`)
- **Apresentação de Alto Padrão**: Título chamativo *"Concorra a uma Air Fryer!"*, fotografia comercial de estúdio do produto, explicação do propósito beneficente em prol da formatura da turma e valor de **R$ 5,00** por cota em evidência.
- **Grade Interativa com 1.000 Números (001 a 1000)**:
  - Status em tempo real: **Disponível** (verde suave discreto), **Selecionado** (preto marcante de alto contraste) e **Reservado / Vendido** (cinza bloqueado).
  - Seleção de uma ou múltiplas cotas com cálculo dinâmico e instantâneo do valor total (1 = R$ 5, 2 = R$ 10, 5 = R$ 25, 10 = R$ 50...).
  - Recursos de busca por número da sorte, filtros e seleção aleatória de cotas (+1, +5, +10 números).
  - Navegação suave em abas por centenas (001-100, 101-200... e "Ver Todos").
- **Formulário com Validação**: Nome completo, telefone com DDD (máscara automática) e e-mail opcional.
- **Seção Integrada de Pagamento Pix & Emissão de Comprovante**:
  - Exibição detalhada de todas as informações da compra (Nome, telefone, código único do bilhete, cotas escolhidas e valor total).
  - Chave Pix e nome do titular configurados pelos organizadores.
  - Geração de código Pix Copia e Cola no padrão EMV BR Code oficial com CRC16 válido.
  - QR Code Pix gerado dinamicamente para o valor e identificador da transação.
  - Botões rápidos com feedback visual ("Copiar Código Pix", "Copiar Chave", "Copiar Código do Bilhete").
  - Botão destacado **"Baixar Meu Comprovante (PDF)"** para download imediato do recibo oficial com seus números da sorte.
  - Botão para o comprador avisar que já pagou via Pix (dispara confetes e atualiza o status para conferência da comissão).
- **Central Interativa de Testes do Sistema (Modo de Simulação)**:
  - Botão flutuante permanente `🧪 TESTAR SISTEMA` na landing page.
  - **Simulação Completa em 1-Clique**: Escolhe 2 cotas livres, preenche os dados, reserva, leva para a seção de pagamento com Pix e baixa o comprovante PDF automaticamente.
  - **Simular Confirmação do Pagamento**: Aprova a compra na hora e baixa o comprovante atualizado com selo de pagamento confirmado.
  - **Popular Rifa com 15 Compradores Fictícios**: Preenche a rifa com nomes reais para testar a grade e o faturamento no Painel Admin.
  - **Testar Sorteio Oficial**: Acesso direto ao sorteio eletrônico auditável.
  - **Baixar PDF Modelo**: Validação visual do recibo.
  - **Resetar Banco de Dados**: Restaura os 1000 números disponíveis e limpa os dados de teste para o lançamento oficial.
- **Consulta Pública de Bilhetes**: Seção onde o comprador pode digitar seu telefone ou código a qualquer momento para verificar o status e baixar novamente o PDF.

---

### 2. Painel de Gestão dos Organizadores (`admin.html`)
- **Acesso Protegido por Senha**: Senha padrão inicial: `admin` (pode ser alterada no próprio painel).
- **Métricas em Tempo Real**:
  - Total arrecadado em R$ com pagamentos confirmados.
  - Total pendente em reservas aguardando Pix.
  - Quantidade de números vendidos, reservados e livres.
  - Barra de progresso da meta da formatura.
- **Gerenciamento de Participações**:
  - Tabela com pesquisa instantânea por nome, telefone, código ou número.
  - Filtros por status (*Todos, Aguardando Pix, Confirmados*).
  - Ação rápida de **Confirmar Pagamento** com 1 clique (atualiza status e bilhete para aprovado).
  - Ação de **Liberar / Cancelar** números que não foram pagos.
  - Emissão e download do comprovante em PDF de qualquer participante.
  - **Exportação para Planilha CSV / Excel** com suporte a acentuação UTF-8.
- **Configurações Dinâmicas da Campanha**:
  - Chave Pix.
  - Nome do Titular da Chave.
  - Tipo de Chave (Aleatória, CPF, CNPJ, Telefone ou E-mail).
  - Instruções adicionais de pagamento.
  - E-mail administrativo para notificações de novas compras.
  - Tempo limite de expiração de reservas (padrão 20 minutos).
  - Conexão opcional com Supabase na nuvem.
- **Sistema de Sorteio Oficial Auditável**:
  - Sorteia aleatoriamente entre **apenas os números com pagamento confirmado**.
  - Animação eletrizante estilo roleta/shuffle em alta velocidade até a revelação.
  - Exibição destacada do ganhador e do número vencedor.
  - Chuva de confetes comemorativa.
  - Registro histórico permanente de sorteios para consulta pública.

---

## 🚀 Como Executar o Projeto

Não é necessário instalar nenhum programa adicional, compilador ou Node.js. O projeto foi arquitetado em HTML5, JavaScript moderno e Tailwind CSS nativo.

### Método 1: Duplo Clique Direto
- Abra o arquivo `index.html` diretamente em qualquer navegador moderno (Google Chrome, Microsoft Edge, Firefox, Safari).
- Para acessar o painel administrativo, abra `admin.html` (senha inicial: `admin`).

### Método 2: Script `iniciar_servidor.bat`
- Dê um duplo clique no arquivo `iniciar_servidor.bat` na pasta do projeto. Ele abrirá a landing page no seu navegador padrão.

---

## 🗄️ Integração com Banco de Dados Supabase (Opcional na Nuvem)

O projeto possui **Modo Dual Inteligente**:
1. **Modo Local**: Funciona imediatamente sem internet ou banco externo, persistindo números, participantes, configurações e sorteios no armazenamento local.
2. **Modo Nuvem (Supabase)**:
   - Crie uma conta gratuita em [supabase.com](https://supabase.com).
   - Crie um novo projeto.
   - No menu lateral do Supabase, clique em **SQL Editor**.
   - Abra o arquivo `supabase_schema.sql` deste projeto, copie todo o conteúdo, cole no SQL Editor do Supabase e clique em **Run**.
   - Vá em **Project Settings > API** e copie a **Project URL** e a **anon public key**.
   - No painel administrativo da rifa (`admin.html`), vá na aba **Configurações Pix & Sistema**, cole a URL e a Anon Key nos campos correspondentes e clique em **Salvar Configurações**.

Pronto! Os dados passarão a ser gravados e sincronizados na nuvem em tempo real!

---

## 📧 Notificações Administrativas por E-mail

A cada nova reserva de cotas registrada, o sistema compõe e despacha os dados:
- Nome do comprador
- Telefone
- E-mail
- Números escolhidos
- Valor total
- Data e horário
- Código único de participação

No painel de configurações (`admin.html`), você pode definir o e-mail de destino (ex: `terceirao.augustodelima@gmail.com`). Para conectar com envio de e-mails em produção, você pode opcionalmente integrar com o serviço [EmailJS](https://www.emailjs.com) ou um webhook no campo de URL.

---

## 🛡️ Prevenção contra Números Duplicados e Expiração de Reserva

- O sistema aplica verificação atômica de disponibilidade antes de registrar a reserva.
- Cada reserva possui um cronômetro de expiração configurável (padrão de 20 minutos). Se o pagamento não for conferido pelos organizadores dentro do prazo, os números voltam a ficar disponíveis para compra.

---

## 📁 Estrutura de Arquivos

```
Rifa Air Fryer/
├── index.html                   # Landing page pública da rifa
├── admin.html                   # Painel administrativo protegido por senha
├── iniciar_servidor.bat         # Atalho de inicialização rápida
├── supabase_schema.sql          # Script SQL para o Supabase
├── README.md                    # Documentação do projeto
├── css/
│   └── styles.css               # Estilos customizados e tipografia esportiva
├── js/
│   ├── config.js                # Parâmetros padrão e chaves da campanha
│   ├── pix.js                   # Gerador oficial de Pix EMV BR Code (CRC16)
│   ├── pdfGenerator.js          # Emissor de Comprovante de Participação em PDF
│   ├── supabaseClient.js        # Integração e sincronização do banco de dados
│   ├── raffleGrid.js            # Gerenciador da grade de 1000 números
│   ├── emailNotification.js    # Serviço de notificação por e-mail
│   ├── admin.js                 # Lógica do painel de administração e sorteio
│   └── app.js                   # Orquestrador da landing page
└── assets/
    ├── favicon.svg              # Ícone oficial
    └── images/
        ├── airfryer.jpg         # Fotografia comercial da Air Fryer
        └── logo-escola.svg      # Logo da turma de formandos
```
