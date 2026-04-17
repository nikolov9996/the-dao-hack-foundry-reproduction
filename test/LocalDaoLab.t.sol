// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {console2} from "forge-std/console2.sol";
import {Test} from "forge-std/Test.sol";
import {LocalDaoAttacker} from "../src/LocalDaoAttacker.sol";
import {LocalDaoLab} from "../src/LocalDaoLab.sol";

contract LocalDaoLabTest is Test {
    uint256 internal constant DAO_TREASURY = 100 ether;
    uint256 internal constant ATTACKER_SEED = 1 ether;

    LocalDaoLab internal dao;
    LocalDaoAttacker internal attacker;
    address internal treasuryFunder;

    function setUp() external {
        dao = new LocalDaoLab();
        attacker = new LocalDaoAttacker(dao);
        treasuryFunder = makeAddr("treasuryFunder");

        vm.deal(treasuryFunder, DAO_TREASURY);
        vm.prank(treasuryFunder);
        dao.deposit{value: DAO_TREASURY}();
    }

    /**
     * Here we have a "playground" with 3 rounds by default (you can play your way around with the rounds)
     */
    function testLab_MultipleRounds() external {
        uint8 attackRounds = 3;
        attacker.setRounds(attackRounds);
        uint256 totalStolen = ATTACKER_SEED * attackRounds;

        uint256 daoBefore = address(dao).balance;

        attacker.attack{value: ATTACKER_SEED}();

        uint256 daoAfter = address(dao).balance;
        uint256 stolen = daoBefore - daoAfter;

        console2.log("DAO before attack (wei):", daoBefore);
        console2.log("Stolen funds (wei):", stolen);
        console2.log("DAO after attack (wei):", daoAfter);
        console2.log("Attacker balance (wei):", address(attacker).balance);

        assertEq(attacker.roundsUsed(), 3);
        assertEq(stolen, totalStolen); // seed * 3 so we have the exact stolen funds for 3 rounds
        assertEq(address(attacker).balance, 4 ether); // stolen + seed
    }
}
