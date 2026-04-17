// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract LocalDaoLab {
    mapping(address => uint256) public balances;

    function deposit() external payable {
        balances[msg.sender] += msg.value;
    }

    /// @notice Intentionally vulnerable: sends ETH before zeroing the sender balance.
    function withdrawAll() external {
        uint256 amount = balances[msg.sender];
        require(amount > 0, "no balance");

        (bool success,) = msg.sender.call{value: amount}("");
        require(success, "send failed");

        balances[msg.sender] = 0;
    }

    function daoBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
