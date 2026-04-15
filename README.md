# 🚀 Flex Protocol

A modular smart contract system built with Solidity and Foundry, featuring an ERC20 token (**FLX**) and a decentralized raffle mechanism powered by on-chain logic and Chainlink price feeds.

---

## 🧠 Overview

Flex Protocol is designed as a foundational DeFi system combining:

* 💰 **ERC20 Token (FlexToken)**
* 🎟️ **Raffle Mechanism (FlexRaffle)**
* 🔗 **Chainlink Price Feeds Integration**

The architecture separates concerns between token logic and application logic, enabling scalability and future upgrades like staking, governance, and VRF-based randomness.

---

## 🧩 Architecture

```
User → FlexRaffle → FlexToken
         ↓
   Chainlink Price Feed
```

### 🔹 FlexToken

* ERC20-compliant token
* Pausable transfers
* Burnable tokens
* Owner-controlled pause/unpause

### 🔹 FlexRaffle

* Accepts ETH based on USD-denominated entry fee
* Distributes FLX tokens to users
* Allows users to enter raffle using FLX
* Tracks participants and prevents duplicate entries
* Uses pseudo-randomness (upgradeable to VRF)

---

## ⚙️ Tech Stack

* 🧪 Foundry (Forge, Cast, Anvil)
* 🧾 Solidity ^0.8.18
* 🔐 OpenZeppelin Contracts
* 🔗 Chainlink Price Feeds

---

## 📦 Installation

```bash
git clone https://github.com/your-username/FlexToken.git
cd FlexToken
forge install
```

---

## 🛠️ Build

```bash
forge build
```

---

## 🧪 Test

```bash
forge test -vvv
```

---

## 🚀 Deployment

```bash
forge script script/DeployFlexRaffle.s.sol --rpc-url <RPC_URL> --private-key <PRIVATE_KEY> --broadcast
```

---

## 🔍 Key Features

* ✅ Modular contract design
* ✅ On-chain token distribution
* ✅ ETH → USD conversion using Chainlink
* ✅ Secure transfer handling with OpenZeppelin
* ✅ Raffle participation tracking
* 🚧 Upgrade path to Chainlink VRF for verifiable randomness

---

## ⚠️ Known Limitations

* ❗ Uses pseudo-randomness (not production-safe)
* ❗ No automation (manual raffle execution)
* ❗ No staking or reward distribution yet

---

## 🛣️ Roadmap

* [ ] Integrate Chainlink VRF for randomness
* [ ] Add staking mechanism
* [ ] Introduce DAO governance
* [ ] Automate raffle execution (Chainlink Keepers)
* [ ] Frontend integration (Next.js + Ethers.js)

---

## 👨‍💻 Author

**Supravo Sarkar**

* Smart Contract Developer
* Focus: Solidity, Foundry, DeFi Systems

---

## 📜 License

MIT License

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome.

---

## ⭐ Acknowledgements

* OpenZeppelin for secure smart contract standards
* Chainlink for decentralized oracle infrastructure
* Foundry for blazing fast Solidity development

---

> “The more I build, the more I understand.” 🚀
