// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;


import {Test} from "forge-std/Test.sol";
import {Staking} from "../src/Stake.sol";
import {TaesvinkCoin} from "../src/MockERC20.sol";


event Staked(address indexed user, uint256 amount);

contract StakeTest is Test {
    Staking staking;
    TaesvinkCoin token;
    address user = address(0x123);

    uint256 constant initialSupply = 1_000_000 ether;
    uint256 constant rewardRate = 10 ether;


    function setUp() public {
        token = new TaesvinkCoin("Taesvink Coin","TSV", 1_000_000 ether);
        staking = new Staking(address(token), rewardRate);

        token.transfer(user,100 ether);

        vm.prank(user);
        token.approve(address(staking), type(uint256).max);
    }

    function testStake() public {
        uint256 amount = 50 ether;


        vm.expectEmit(true, true, false, true);
        emit Staked(user, amount);

        vm.prank(user);
        staking.stake(amount);

        assertEq(token.balanceOf(address(staking)), amount, "Staking contract did not receive tokens");

        assertEq(token.balanceOf(user),100 ether - amount, "User balance not reduced");


        (uint256 stakedAmount, uint256 startTime, bool claimed) = staking.stakes(user);
        assertEq(stakedAmount, amount,"Incorrect staked amount");
        assertEq(claimed, false, "claimed flag should be false");
        assertEq(startTime, block.timestamp, "Start time mismatch");

    }

    function testStakeFailsIfZeroAmount() public {
        vm.prank(user);
        vm.expectRevert("Amount must be > 0");
        staking.stake(0);
    }

    function testStakeFailsIfAlreadyStaking() public {
        vm.startPrank(user);

        staking.stake(10 ether);

        vm.expectRevert("Already staking");
        staking.stake(5 ether);

        vm.stopPrank();
    }
}