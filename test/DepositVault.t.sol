// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Test} from "forge-std/Test.sol";
import "forge-std/console.sol";    
import "../src/DepositVault.sol";
import "../src/VaultNFT.sol";
import "../src/interfaces/IERC20.sol";

contract DepositVaultTest is Test {
    FactoryDepositVault public factory;
    DepositVault public vault;
    VaultNFT public vaultNFT;
    IERC20 public token;

    address tokenAddress = 0x7D1AfA7B718fb893dB30A3aBc0Cfc608AaCfeBB0;
    address whale = 0x4aaaBfe1cFEd908760c123CaB5c885297DF5a28B;
    uint256 salt = 1;

    address owner = address(2);

    function setUp() public {
        vm.createSelectFork(vm.envString("MAINNET_RPC_URL"));

        factory = new FactoryDepositVault();

        token = IERC20(address(tokenAddress));
    }

    function testcreateVault() public {
        vm.prank(owner);
        factory.createVault(tokenAddress, salt);
    }

    function testGetVaults() public {
        vm.prank(owner);
        factory.createVault(tokenAddress, salt);
        factory.getVaults();

        assertEq(factory.getVaults().length, 1);
    }

    function testaddLiquidity() public {
        vm.prank(owner);
        factory.createVault(tokenAddress, salt);
        address vaultAddr  = factory.getVaults()[0];

        vault = DepositVault(vaultAddr);

        uint amount = 100 * 10 ** 18;

        vm.startPrank(whale);
        
        token.approve(vaultAddr, amount);
        vault.addLiquidity(amount);

        assertEq(vault.balances(whale), amount);
        vm.stopPrank();
    }
    
    function testViewNFTUri() public {
        vm.prank(owner);
        factory.createVault(tokenAddress, salt);
        address vaultAddr  = factory.getVaults()[0];

        vault = DepositVault(vaultAddr);

        uint amount = 100 * 10 ** 18;

        vm.startPrank(whale);
        
        token.approve(vaultAddr, amount);
        vault.addLiquidity(amount);

        assertEq(vault.balances(whale), amount);
        

        VaultNFT nft = factory.nft();

        string memory uri = nft.tokenURI(1);

        console.log("NFT URI:", uri);
        vm.stopPrank();
    }

}
