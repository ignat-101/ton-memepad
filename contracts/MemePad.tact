pragma ton;

import "@ton/core";

// Bonding curve constants
const PRECISION: Int = 1000000000; // 1e9 for fixed-point math
const INITIAL_PRICE: Int = 1000000; // 0.001 TON in nanoTONs
const SLOPE: Int = 1000; // Price increase per token

message BuyTokens {
    amount: Int;
}

message SellTokens {
    tokenAmount: Int;
}

// Main MemePad contract
contract MemePad {
    // State variables
    name: String;
    symbol: String;
    description: String;
    imageUrl: String;
    
    totalSupply: Int;
    maxSupply: Int;
    currentPrice: Int;
    reserveBalance: Int; // TONs collected
    
    creator: Address;
    createdAt: Int;
    isGraduated: Bool; // Graduated to DEX
    dexAddress: Address;
    
    // Mapping for balances (simplified, in real TACT use dictionaries)
    balances: map<Address, Int>;
    
    init(
        name: String,
        symbol: String,
        description: String,
        imageUrl: String,
        maxSupply: Int,
        creator: Address
    ) {
        self.name = name;
        self.symbol = symbol;
        self.description = description;
        self.imageUrl = imageUrl;
        self.maxSupply = maxSupply;
        self.creator = creator;
        
        self.totalSupply = 0;
        self.currentPrice = INITIAL_PRICE;
        self.reserveBalance = 0;
        self.createdAt = now();
        self.isGraduated = false;
        
        // Creator gets initial balance (optional)
        self.balances[creator] = 0;
    }
    
    // Calculate price for amount of tokens using linear bonding curve
    fun calculateBuyPrice(amount: Int): Int {
        let totalCost: Int = 0;
        let currentSupply: Int = self.totalSupply;
        
        // Sum prices for each token (linear curve: price = base + slope * supply)
        let i: Int = 0;
        while (i < amount) {
            let tokenPrice: Int = INITIAL_PRICE + (SLOPE * (currentSupply + i) / PRECISION);
            totalCost = totalCost + tokenPrice;
            i = i + 1;
        }
        
        return totalCost;
    }
    
    // Calculate return for selling tokens
    fun calculateSellReturn(tokenAmount: Int): Int {
        let totalReturn: Int = 0;
        let currentSupply: Int = self.totalSupply;
        
        let i: Int = 0;
        while (i < tokenAmount) {
            let tokenPrice: Int = INITIAL_PRICE + (SLOPE * (currentSupply - i - 1) / PRECISION);
            totalReturn = totalReturn + tokenPrice;
            i = i + 1;
        }
        
        return totalReturn;
    }
    
    // Buy tokens
    receive("buy") {
        // In TACT, we'd parse the message body properly
        // This is simplified logic
        let sender: Address = sender();
        let value: Int = context().value;
        
        // Calculate how many tokens can be bought
        let tokensToBuy: Int = 0;
        let remainingValue: Int = value;
        
        // Simplified: buy as many as possible with sent TON
        while (remainingValue >= self.currentPrice && (self.totalSupply + tokensToBuy) < self.maxSupply) {
            remainingValue = remainingValue - self.currentPrice;
            tokensToBuy = tokensToBuy + 1;
            self.currentPrice = INITIAL_PRICE + (SLOPE * (self.totalSupply + tokensToBuy) / PRECISION);
        }
        
        require(tokensToBuy > 0, "Not enough TON sent");
        require(!self.isGraduated, "Token already graduated to DEX");
        
        // Update state
        self.totalSupply = self.totalSupply + tokensToBuy;
        self.reserveBalance = self.reserveBalance + (value - remainingValue);
        
        // Update balance
        let currentBalance: Int = self.balances.get(sender) ?? 0;
        self.balances.set(sender, currentBalance + tokensToBuy);
        
        // Refund remaining TON
        if (remainingValue > 0) {
            sender.transfer(remainingValue);
        }
        
        // Check if graduated (e.g., 80% of max supply)
        if (self.totalSupply >= (self.maxSupply * 80 / 100)) {
            self.graduateToDex();
        }
    }
    
    // Sell tokens
    receive("sell") {
        let sender: Address = sender();
        let senderBalance: Int = self.balances.get(sender) ?? 0;
        
        // In real implementation, parse tokenAmount from message
        let tokenAmount: Int = senderBalance; // Simplified: sell all
        
        require(tokenAmount > 0, "No tokens to sell");
        require(!self.isGraduated, "Token graduated, use DEX");
        require(sender != self.creator, "Creator cannot sell (anti-rug)");
        
        let returnAmount: Int = self.calculateSellReturn(tokenAmount);
        
        // Update state
        self.totalSupply = self.totalSupply - tokenAmount;
        self.reserveBalance = self.reserveBalance - returnAmount;
        self.balances.set(sender, 0);
        
        // Update price
        self.currentPrice = INITIAL_PRICE + (SLOPE * self.totalSupply / PRECISION);
        
        // Send TON to seller
        sender.transfer(returnAmount);
    }
    
    // Graduate to DEX (STON.fi or DeDust)
    fun graduateToDex() {
        self.isGraduated = true;
        // In real implementation: create pool on DEX, transfer liquidity
        // This would involve calling DEX factory contract
    }
    
    // Get contract info
    receive("get_info") {
        let info: cell = beginCell()
            .storeString(self.name)
            .storeString(self.symbol)
            .storeInt(self.totalSupply)
            .storeInt(self.maxSupply)
            .storeInt(self.currentPrice)
            .storeAddress(self.creator)
            .storeBool(self.isGraduated)
            .endCell();
            
        sender().transfer(0, info);
    }
}
