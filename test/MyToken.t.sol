pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/MyToken.sol";

contract MyTokenTest is Test {
    MyToken token;
    address owner = address(this);
    address user = address(0x1);
    address user2 = address(0x2);

    function setUp() public {
        token = new MyToken(1000 ether);
    }

    // Initial supply tests
    function testInitialSupply() public view {
        assertEq(token.balanceOf(owner), 1000 ether);
    }

    function testTotalSupply() public view {
        assertEq(token.totalSupply(), 1000 ether);
    }

    // Token Metadata tests
    function testNameAndSymbol() public view {
        assertEq(token.name(), "MyToken");
        assertEq(token.symbol(), "MTK");
    }

    function testDecimals() public view {
        assertEq(token.decimals(), 18);
    }

    // Minting tests
    function testOwnerCanMint() public {
        token.mint(user, 100 ether);
        assertEq(token.balanceOf(user), 100 ether);
    }

    function testNonOwnerCannotMint() public {
        vm.prank(user);
        vm.expectRevert();
        token.mint(user, 100 ether);
    }

    function testMintincreasesTotalSupply() public {
        token.mint(user, 100 ether);
        assertEq(token.totalSupply(), 1100 ether);
    }

    // Transfers tests
    function testTransfer() public {
        token.transfer(user, 50 ether);
        assertEq(token.balanceOf(user), 50 ether);
        assertEq(token.balanceOf(owner), 950 ether);
    }

    function testTransferEmitEvent() public {
        vm.prank(user);
        vm.expectRevert();
        token.transfer(owner, 1 ether);
    }

    // Allowance - transferFrom test
    function testApproveAndTransferFrom() public {
        token.approve(user, 100 ether);
        assertEq(token.allowance(owner, user), 100 ether);

        vm.prank(user);
        token.transferFrom(owner, user2, 60 ether);

        assertEq(token.balanceOf(user2), 60 ether);
        assertEq(token.allowance(owner, user), 40 ether);
    }

    // Burn tests
    function testBurnOwnTokens() public {
        token.burn(100 ether);
        assertEq(token.balanceOf(owner), 900 ether);
        assertEq(token.totalSupply(), 900 ether);
    }

    function testCannotBurnMoreThanBalance() public {
        vm.prank(user);
        vm.expectRevert();
        token.burn(1 ether);
    }

    function testBurnFrom() public {
        token.approve(user, 100 ether);

        vm.prank(user);
        token.burnFrom(owner, 60 ether);

        assertEq(token.balanceOf(owner), 940 ether);
        assertEq(token.totalSupply(), 940 ether);
        assertEq(token.allowance(owner, user), 40 ether);
    }

    // Edge case : mint to address(0)
    function testCannotMintToZeroAddress() public {
        vm.expectRevert();
        token.mint(address(0), 100 ether);
    }
}
