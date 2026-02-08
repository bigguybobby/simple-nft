// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/SimpleNFT.sol";

contract SimpleNFTTest is Test {
    SimpleNFT nft;
    address alice = makeAddr("alice");
    address bob = makeAddr("bob");

    function setUp() public {
        nft = new SimpleNFT("TestNFT", "TNFT");
    }

    function test_constructor() public view {
        assertEq(nft.name(), "TestNFT");
        assertEq(nft.symbol(), "TNFT");
        assertEq(nft.owner(), address(this));
    }

    function test_mint() public {
        uint256 id = nft.mint(alice, "ipfs://abc");
        assertEq(id, 0);
        assertEq(nft.ownerOf(0), alice);
        assertEq(nft.balanceOf(alice), 1);
        assertEq(nft.tokenURI(0), "ipfs://abc");
        assertEq(nft.totalSupply(), 1);
    }

    function test_mint_multiple() public {
        nft.mint(alice, "a");
        nft.mint(alice, "b");
        nft.mint(bob, "c");
        assertEq(nft.balanceOf(alice), 2);
        assertEq(nft.balanceOf(bob), 1);
        assertEq(nft.totalSupply(), 3);
    }

    function test_mint_notOwner() public {
        vm.prank(alice);
        vm.expectRevert("not owner");
        nft.mint(alice, "x");
    }

    function test_mint_zeroAddress() public {
        vm.expectRevert("zero address");
        nft.mint(address(0), "x");
    }

    function test_transferFrom() public {
        nft.mint(alice, "x");
        vm.prank(alice);
        nft.transferFrom(alice, bob, 0);
        assertEq(nft.ownerOf(0), bob);
        assertEq(nft.balanceOf(alice), 0);
        assertEq(nft.balanceOf(bob), 1);
    }

    function test_transferFrom_zeroAddress() public {
        nft.mint(alice, "x");
        vm.prank(alice);
        vm.expectRevert("zero address");
        nft.transferFrom(alice, address(0), 0);
    }

    function test_transferFrom_notOwner() public {
        nft.mint(alice, "x");
        vm.prank(bob);
        vm.expectRevert("not authorized");
        nft.transferFrom(alice, bob, 0);
    }

    function test_transferFrom_wrongFrom() public {
        nft.mint(alice, "x");
        vm.prank(bob);
        vm.expectRevert("not owner");
        nft.transferFrom(bob, alice, 0);
    }

    function test_approve_and_transferFrom() public {
        nft.mint(alice, "x");
        vm.prank(alice);
        nft.approve(bob, 0);
        assertEq(nft.getApproved(0), bob);

        vm.prank(bob);
        nft.transferFrom(alice, bob, 0);
        assertEq(nft.ownerOf(0), bob);
        assertEq(nft.getApproved(0), address(0)); // cleared
    }

    function test_approve_notAuthorized() public {
        nft.mint(alice, "x");
        vm.prank(bob);
        vm.expectRevert("not authorized");
        nft.approve(bob, 0);
    }

    function test_setApprovalForAll() public {
        vm.prank(alice);
        nft.setApprovalForAll(bob, true);
        assertTrue(nft.isApprovedForAll(alice, bob));
    }

    function test_approvalForAll_transferFrom() public {
        nft.mint(alice, "x");
        vm.prank(alice);
        nft.setApprovalForAll(bob, true);

        vm.prank(bob);
        nft.transferFrom(alice, bob, 0);
        assertEq(nft.ownerOf(0), bob);
    }

    function test_approvalForAll_approve() public {
        nft.mint(alice, "x");
        vm.prank(alice);
        nft.setApprovalForAll(bob, true);

        // Bob can approve on behalf of alice
        vm.prank(bob);
        nft.approve(makeAddr("carol"), 0);
        assertEq(nft.getApproved(0), makeAddr("carol"));
    }

    function test_transferOwnership() public {
        nft.transferOwnership(alice);
        assertEq(nft.owner(), alice);
    }

    function test_transferOwnership_notOwner() public {
        vm.prank(alice);
        vm.expectRevert("not owner");
        nft.transferOwnership(alice);
    }

    function test_transferOwnership_zero() public {
        vm.expectRevert("zero address");
        nft.transferOwnership(address(0));
    }
}
