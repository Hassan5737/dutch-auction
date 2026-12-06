// SPDX-License-Identifier: MIT
pragma solidity ^0.8.37;

interface IERC721 {
    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) external;
}

contract DutchAuction {
    uint256 private constant DURATION = 100;

    IERC721 public immutable nft;
    uint256 public immutable nftId;

    address payable public immutable seller;

    uint256 public immutable startingPrice;
    uint256 public immutable discountRate;

    uint256 public startAt;
    uint256 public expiresAt;

    bool public started;
    bool public stopped;

    event Start(uint256 startAt, uint256 expiresAt);
    event Buy(address indexed buyer, uint256 price);

    constructor(
        uint256 _startingPrice,
        uint256 _discountRate,
        address _nft,
        uint256 _nftId
    ) {
        require(
            _startingPrice >= _discountRate * DURATION,
            "starting price < min"
        );

        seller = payable(msg.sender);
        startingPrice = _startingPrice;
        discountRate = _discountRate;
        nft = IERC721(_nft);
        nftId = _nftId;
    }

    function start() external {
        require(msg.sender == seller, "not seller");
        require(!started, "already started");

        started = true;
        startAt = block.timestamp;
        expiresAt = block.timestamp + DURATION;

        emit Start(startAt, expiresAt);

        nft.transferFrom(msg.sender, address(this), nftId);
    }

    function getPrice() public view returns (uint256) {
        require(started, "not started");

        uint256 timeElapsed = block.timestamp - startAt;
        uint256 discount = discountRate * timeElapsed;

        return startingPrice - discount;
    }

    function buy() external payable {
        require(started, "not started");
        require(!stopped, "auction completed");
        // forge-lint: disable-next-line
        require(block.timestamp < expiresAt, "auction expired");

        uint256 price = getPrice();
        require(msg.value >= price, "ETH < price");

        stopped = true;

        emit Buy(msg.sender, price);

        uint256 refund = msg.value - price;

        if (refund > 0) {
            (bool refundSuccess,) = msg.sender.call{value: refund}("");
            require(refundSuccess, "refund failed");
        }

        (bool paymentSuccess,) = seller.call{value: price}("");
        require(paymentSuccess, "seller payment failed");

        nft.transferFrom(address(this), msg.sender, nftId);
    }
}