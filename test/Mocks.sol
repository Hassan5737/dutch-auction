// SPDX-License-Identifier: MIT
pragma solidity ^0.8.37;

import "../src/DutchAuction.sol";

contract MockNFT {
    mapping(uint256 => address) public ownerOf;

    function mint(address to, uint256 tokenId) external {
        ownerOf[tokenId] = to;
    }

    function transferFrom(address from, address to, uint256 tokenId) external {
        require(ownerOf[tokenId] == from, "not owner");
        ownerOf[tokenId] = to;
    }
}

contract RejectRefundBuyer {
    DutchAuction public auction;

    constructor(address _auction) {
        auction = DutchAuction(_auction);
    }

    function buy() external payable {
        auction.buy{value: msg.value}();
    }

    receive() external payable {
        revert();
    }
}

contract RejectSeller {
    receive() external payable {
        revert();
    }

    function createAuction(
        uint256 startingPrice,
        uint256 discountRate,
        address nft,
        uint256 nftId
    ) external returns (DutchAuction) {
        return new DutchAuction(startingPrice, discountRate, nft, nftId);
    }

    function startAuction(DutchAuction auction) external {
        auction.start();
    }
}