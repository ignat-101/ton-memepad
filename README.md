# TON MemePad - Pump.fun on TON

A complete meme coin launchpad for TON blockchain, inspired by pump.fun on Solana.

## Features

- 🚀 One-click meme coin creation
- 📈 Bonding curve pricing (price increases with supply)
- 🔒 Anti-rug: creators cannot sell immediately
- 🎓 Auto-graduation to DEX when threshold reached
- 💼 TON Connect wallet integration
- 🔥 Real-time price updates

## Project Structure

```
ton-memepad/
├── contracts/          # TACT smart contracts
│   └── MemePad.tact
├── backend/           # Node.js/TypeScript backend
│   ├── src/index.ts
│   ├── package.json
│   └── tsconfig.json
├── frontend/          # Web interface
│   └── index.html
└── README.md
```

## Quick Start

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment

Create `backend/.env`:

```env
PORT=3000
TON_ENDPOINT=https://toncenter.com/api/v2/jsonRPC
TON_API_KEY=your_api_key_here
APP_URL=http://localhost:3000
```

### 3. Compile Smart Contract

Install TACT compiler:

```bash
npm install -g @tact-lang/compiler
```

Compile contract:

```bash
cd contracts
tact MemePad.tact
```

### 4. Run Backend

```bash
cd backend
npm run dev
```

### 5. Open Frontend

Open `frontend/index.html` in browser or serve it:

```bash
cd frontend
python3 -m http.server 8080
```

## Smart Contract Features

The `MemePad.tact` contract includes:

- **Bonding Curve**: Linear price curve (price = base + slope * supply)
- **Buy/Sell Functions**: Users can buy/sell tokens directly via the contract
- **Anti-rug**: Creator cannot sell tokens (prevents rugs)
- **Auto-graduation**: When 80% of max supply is reached, token graduates to DEX
- **Reserve Balance**: Contract holds TON reserves for token redemption

## API Endpoints

- `GET /api/tokens` - List all tokens
- `GET /api/tokens/:address` - Get token details
- `POST /api/tokens/create` - Create new token
- `POST /api/tokens/:address/buy` - Buy tokens
- `POST /api/tokens/:address/sell` - Sell tokens

## Next Steps for Production

1. **Deploy Contract**: Use TON CLI to deploy compiled contract
2. **Add Database**: Replace in-memory storage with PostgreSQL/MongoDB
3. **Integrate Real DEX**: Connect to STON.fi or DeDust for graduation
4. **Add Trading UI**: Enhanced charts, order book, etc.
5. **Security Audit**: Get contract audited before mainnet

## Technologies Used

- **Smart Contract**: TACT (TON's native language)
- **Backend**: Node.js, TypeScript, Express
- **Wallet**: TON Connect SDK
- **Blockchain**: TON (The Open Network)

## License

MIT

Built with ❤️ for TON ecosystem
