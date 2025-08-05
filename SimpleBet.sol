// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SimpleBet {
    address public owner;
    address payable public player1;
    address payable public player2;
    uint public betAmount;
    bool public gameStarted;
    bool public gameEnded;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this.");
        _;
    }

    modifier onlyPlayers() {
        require(msg.sender == player1 || msg.sender == player2, "Only players can call this.");
        _;
    }

    function startGame() external payable {
        require(!gameStarted, "Game already started.");
        require(msg.value > 0, "Bet amount must be > 0.");
        
        player1 = payable(msg.sender);
        betAmount = msg.value;
        gameStarted = true;
    }

    function joinGame() external payable {
        require(gameStarted, "Game has not started.");
        require(player2 == address(0), "Game is full.");
        require(msg.value == betAmount, "Bet amount must match.");
        
        player2 = payable(msg.sender);
    }

    function declareWinner(address winner) external onlyOwner {
        require(player1 != address(0) && player2 != address(0), "Game not full.");
        require(!gameEnded, "Game already ended.");
        require(winner == player1 || winner == player2, "Invalid winner address.");

        payable(winner).transfer(address(this).balance);
        gameEnded = true;
    }

    function resetGame() external onlyOwner {
        require(gameEnded, "Game not ended yet.");
        player1 = payable(address(0));
        player2 = payable(address(0));
        betAmount = 0;
        gameStarted = false;
        gameEnded = false;
    }

    function getBalance() external view returns (uint) {
        return address(this).balance;
    }
}
