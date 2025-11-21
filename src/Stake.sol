// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {TaesvinkCoin} from "src/MockERC20.sol";

contract Staking {
    struct StakeInfo {
        uint256 amount;
        uint256 startTime;
        bool claimed;
    }

    TaesvinkCoin public token;
    uint256 public rewardRate;
    uint256 public stakingDuration = 4 days;

    address public owner;
    mapping(address => StakeInfo> public stakes;

    event Staked(address indexed user, uint256 amount);
    event Claimed(address indexed user, uint256 reward);
    event Withdrawn(address indexed user, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Invalid Owner");
        _;
    }

    constructor(address _token, uint256 _rewardRate) {
        owner = msg.sender;
        token = TaesvinkCoin(_token);
        rewardRate = _rewardRate;
    }

    function stake(uint256 amount) external {
        require(amount > 0, "Amount must be > 0");
        require(token.balanceOf(msg.sender) >= amount, "Insufficient token balance");
        require(stakes[msg.sender].amount == 0, "Already staking");

        require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");

        stakes[msg.sender] = StakeInfo({
            amount: amount,
            startTime: block.timestamp,
            claimed: false
        });

        emit Staked(msg.sender, amount);
    }

    function claim() external {
        StakeInfo storage info = stakes[msg.sender];
        require(info.amount > 0, "No stake");
        require(block.timestamp >= info.startTime + stakingDuration, "Not matured");
        require(!info.claimed, "Already claimed");

        uint256 reward = (info.amount * rewardRate) / 1e18; // rewardRate expected as 1e18 precision
        info.claimed = true;

        require(token.transfer(msg.sender, reward), "Reward transfer failed");

        emit Claimed(msg.sender, reward);
    }

    function withdraw() external {
        StakeInfo storage info = stakes[msg.sender];
        require(info.amount > 0, "Nothing staked");
        require(block.timestamp >= info.startTime + stakingDuration, "Not matured");

        uint256 amount = info.amount;
        info.amount = 0;

        require(token.transfer(msg.sender, amount), "Withdraw failed");

        emit Withdrawn(msg.sender, amount);
    }

    function setRewardRate(uint256 _rate) external onlyOwner {
        rewardRate = _rate;
    }

    function withdrawUnusedTokens(uint256 amount) external onlyOwner {
        require(token.transfer(owner, amount), "Transfer failed");
    }
}
