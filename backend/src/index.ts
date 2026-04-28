import express, { Request, Response } from 'express';
import cors from 'cors';
import dotenv from 'dotenv';
import { TonClient, WalletContractV4, internal, SendMode } from 'ton';
import { mnemonicToPrivateKey } from 'ton-crypto';
import { TonConnect } from '@tonconnect/sdk';

dotenv.config();

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// TON Client setup
const client = new TonClient({
    endpoint: process.env.TON_ENDPOINT || 'https://toncenter.com/api/v2/jsonRPC',
    apiKey: process.env.TON_API_KEY
});

// In-memory storage for created tokens (use DB in production)
interface Token {
    address: string;
    name: string;
    symbol: string;
    description: string;
    imageUrl: string;
    creator: string;
    totalSupply: number;
    maxSupply: number;
    currentPrice: number;
    createdAt: number;
    isGraduated: boolean;
}

const tokens: Map<string, Token> = new Map();

// API Routes
app.get('/api/health', (req: Request, res: Response) => {
    res.json({ status: 'ok', timestamp: Date.now() });
});

// Get all tokens
app.get('/api/tokens', (req: Request, res: Response) => {
    const tokenList = Array.from(tokens.values());
    res.json({ tokens: tokenList });
});

// Get specific token
app.get('/api/tokens/:address', (req: Request, res: Response) => {
    const token = tokens.get(req.params.address);
    if (!token) {
        return res.status(404).json({ error: 'Token not found' });
    }
    res.json({ token });
});

// Create new token (deploy contract)
app.post('/api/tokens/create', async (req: Request, res: Response) => {
    try {
        const { name, symbol, description, imageUrl, maxSupply, creatorAddress } = req.body;
        
        // Validate input
        if (!name || !symbol || !creatorAddress) {
            return res.status(400).json({ error: 'Missing required fields' });
        }
        
        // In production: Deploy actual TACT contract here
        // For now, simulate deployment
        const mockAddress = `EQ${Math.random().toString(36).substring(2, 15)}`;
        
        const newToken: Token = {
            address: mockAddress,
            name,
            symbol,
            description: description || '',
            imageUrl: imageUrl || '',
            creator: creatorAddress,
            totalSupply: 0,
            maxSupply: maxSupply || 1000000000,
            currentPrice: 0.001, // Initial price in TON
            createdAt: Date.now(),
            isGraduated: false
        };
        
        tokens.set(mockAddress, newToken);
        
        res.json({
            success: true,
            token: newToken,
            message: 'Token created successfully. Deploy contract using TACT compiler.'
        });
    } catch (error) {
        console.error('Error creating token:', error);
        res.status(500).json({ error: 'Internal server error' });
    }
});

// Buy tokens
app.post('/api/tokens/:address/buy', async (req: Request, res: Response) => {
    const token = tokens.get(req.params.address);
    if (!token) {
        return res.status(404).json({ error: 'Token not found' });
    }
    
    const { amount, buyerAddress } = req.body;
    
    // Calculate cost based on bonding curve
    const bondingCurveSlope = 0.000001; // Price increase per token
    let totalCost = 0;
    for (let i = 0; i < amount; i++) {
        totalCost += token.currentPrice + (bondingCurveSlope * (token.totalSupply + i));
    }
    
    // Update token state
    token.totalSupply += amount;
    token.currentPrice = token.currentPrice + (bondingCurveSlope * token.totalSupply);
    
    // Check graduation
    if (token.totalSupply >= token.maxSupply * 0.8) {
        token.isGraduated = true;
    }
    
    res.json({
        success: true,
        cost: totalCost,
        newSupply: token.totalSupply,
        newPrice: token.currentPrice,
        isGraduated: token.isGraduated
    });
});

// Sell tokens
app.post('/api/tokens/:address/sell', async (req: Request, res: Response) => {
    const token = tokens.get(req.params.address);
    if (!token) {
        return res.status(404).json({ error: 'Token not found' });
    }
    
    const { amount, sellerAddress } = req.body;
    
    if (sellerAddress === token.creator) {
        return res.status(403).json({ error: 'Creator cannot sell tokens (anti-rug)' });
    }
    
    // Calculate return
    const bondingCurveSlope = 0.000001;
    let totalReturn = 0;
    for (let i = 0; i < amount; i++) {
        totalReturn += token.currentPrice - (bondingCurveSlope * (token.totalSupply - i - 1));
    }
    
    // Update state
    token.totalSupply -= amount;
    token.currentPrice = token.currentPrice - (bondingCurveSlope * token.totalSupply);
    
    res.json({
        success: true,
        returnAmount: totalReturn,
        newSupply: token.totalSupply,
        newPrice: token.currentPrice
    });
});

// TON Connect endpoint for wallet integration
app.get('/api/tonconnect/manifest.json', (req: Request, res: Response) => {
    res.json({
        url: process.env.APP_URL || 'http://localhost:3000',
        name: 'TON MemePad',
        iconUrl: 'https://ton.org/favicon.ico'
    });
});

app.listen(PORT, () => {
    console.log(`🚀 TON MemePad backend running on port ${PORT}`);
});
