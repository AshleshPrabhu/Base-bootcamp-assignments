// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract DeadmansSwitch {
    address public owner;
    address public transferOwner;
    uint256 public lastActiveBlock;

    constructor(address _transferOwner) {
        owner = msg.sender;
        transferOwner = _transferOwner;
        lastActiveBlock = block.number;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    function still_alive() external onlyOwner {
        lastActiveBlock = block.number;
    }

    function claim_funds() external {
        require(msg.sender == transferOwner, "Only beneficiary");
        require(block.number > lastActiveBlock + 10, "Owner still active");
        (bool success, ) = payable(transferOwner).call{value: address(this).balance}("");
        require(success, "Transfer failed");
    }

    function change_transfer_owner(address _transferOwner) external onlyOwner {
        transferOwner = _transferOwner;
    }
    receive() external payable {}
}
