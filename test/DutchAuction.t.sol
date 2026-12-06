// SPDX-License-Identifier: MIT
pragma solidity ^0.8.37;

import "forge-std/Test.sol";
import "../src/DutchAuction.sol";
import "./Mocks.sol";

contract DutchAuctionTest is Test {
    DutchAuction auction;
    MockNFT nft;

    address seller = address(1);
    address buyer = address(2);
    address buyer2 = address(3);

    uint256 constant STARTING_PRICE = 100 ether;
    uint256 constant DISCOUNT_RATE = 1 ether;
    uint256 constant NFT_ID = 1;

    function setUp() public {
        nft = new MockNFT();
        nft.mint(seller, NFT_ID);

        vm.prank(seller);
        auction = new DutchAuction(
            STARTING_PRICE,
            DISCOUNT_RATE,
            address(nft),
            NFT_ID
        );

        vm.deal(buyer, 200 ether);
        vm.deal(buyer2, 200 ether);
    }

    function testConstructorValues() public view {
        assertEq(address(auction.nft()), address(nft));
        assertEq(auction.nftId(), NFT_ID);
        assertEq(auction.seller(), seller);
        assertEq(auction.startingPrice(), STARTING_PRICE);
        assertEq(auction.discountRate(), DISCOUNT_RATE);
    }

    function testRevertConstructorInvalidStartingPrice() public {
        vm.expectRevert("starting price < min");
        vm.prank(seller);
        new DutchAuction(50 ether, 1 ether, address(nft), NFT_ID);
    }

    function testStartAuction() public {
        vm.prank(seller);
        auction.start();

        assertTrue(auction.started());
        assertEq(nft.ownerOf(NFT_ID), address(auction));
    }

    function testRevertStartNotSeller() public {
        vm.expectRevert("not seller");
        vm.prank(buyer);
        auction.start();
    }

    function testRevertStartAlreadyStarted() public {
        vm.prank(seller);
        auction.start();

        vm.expectRevert("already started");
        vm.prank(seller);
        auction.start();
    }

    function testRevertGetPriceBeforeStart() public {
        vm.expectRevert("not started");
        auction.getPrice();
    }

    function testGetPriceAtStart() public {
        vm.prank(seller);
        auction.start();
        assertEq(auction.getPrice(), STARTING_PRICE);
    }

    function testPriceDecreasesOverTime() public {
        vm.prank(seller);
        auction.start();

        vm.warp(block.timestamp + 10);
        assertEq(auction.getPrice(), STARTING_PRICE - 10 ether);
    }

    function testBuyNFT() public {
        vm.prank(seller);
        auction.start();

        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();

        assertEq(nft.ownerOf(NFT_ID), buyer);
        assertTrue(auction.stopped());
    }

    function testSellerReceivesPayment() public {
        vm.prank(seller);
        auction.start();

        uint256 sellerBalanceBefore = seller.balance;

        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();

        assertEq(seller.balance, sellerBalanceBefore + STARTING_PRICE);
    }

    function testRefundExtraETH() public {
        vm.prank(seller);
        auction.start();

        uint256 balanceBefore = buyer.balance;

        vm.prank(buyer);
        auction.buy{value: 120 ether}();

        assertEq(balanceBefore - buyer.balance, STARTING_PRICE);
    }

    function testBuyWithoutRefund() public {
        vm.prank(seller);
        auction.start();

        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();

        assertEq(nft.ownerOf(NFT_ID), buyer);
    }

    function testBuyAfterDiscount() public {
        vm.prank(seller);
        auction.start();

        vm.warp(block.timestamp + 20);
        uint256 price = STARTING_PRICE - 20 ether;

        vm.prank(buyer);
        auction.buy{value: price}();

        assertEq(nft.ownerOf(NFT_ID), buyer);
    }

    function testRevertBuyBeforeStart() public {
        vm.expectRevert("not started");
        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();
    }

    function testRevertBuyInsufficientETH() public {
        vm.prank(seller);
        auction.start();

        vm.expectRevert("ETH < price");
        vm.prank(buyer);
        auction.buy{value: 1 ether}();
    }

    function testRevertBuyExpiredAuction() public {
        vm.prank(seller);
        auction.start();

        vm.warp(block.timestamp + 101);

        vm.expectRevert("auction expired");
        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();
    }

    function testRevertBuyAuctionCompleted() public {
        vm.prank(seller);
        auction.start();

        vm.prank(buyer);
        auction.buy{value: STARTING_PRICE}();

        vm.expectRevert("auction completed");
        vm.prank(buyer2);
        auction.buy{value: STARTING_PRICE}();
    }

    function testRevertIfRefundTransferFails() public {
        vm.prank(seller);
        auction.start();

        RejectRefundBuyer badBuyer = new RejectRefundBuyer(address(auction));
        vm.deal(address(badBuyer), 200 ether);

        vm.expectRevert(bytes("refund failed"));
        badBuyer.buy{value: 120 ether}();
    }

    function testRevertIfSellerTransferFails() public {
        RejectSeller badSeller = new RejectSeller();
        MockNFT localNFT = new MockNFT();
        localNFT.mint(address(badSeller), NFT_ID);

        DutchAuction localAuction = badSeller.createAuction(
            STARTING_PRICE,
            DISCOUNT_RATE,
            address(localNFT),
            NFT_ID
        );

        vm.prank(address(badSeller));
        localAuction.start();

        vm.deal(buyer, 200 ether);

        vm.prank(buyer);
        vm.expectRevert(bytes("seller payment failed"));
        localAuction.buy{value: STARTING_PRICE}();
    }

    function testMockNFTRevertNotOwner() public {
        vm.expectRevert("not owner");
        nft.transferFrom(address(999), address(888), NFT_ID);
    }
}