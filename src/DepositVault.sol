// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "./interfaces/IERC20.sol";
import "./VaultNFT.sol";
import {DepositVault} from "./DepositVault.sol";

contract FactoryDepositVault {
    DepositVault[] public depositvaults;
    address[] public vaultAddress;
    VaultNFT public nft;

    mapping(address => address) public vaultOf;

    constructor() {
        nft = new VaultNFT(address(this));
    }

    event VaultCreated(address vault, address tokenAddress, address owner);

    function createVault(address _tokenAddress, uint256 _salt) external returns (address vaultAddr) {
        require(vaultOf[_tokenAddress] == address(0), "Vault already exists for this token");

        bytes32 saltBytes = keccak256(abi.encodePacked(_salt));

        DepositVault newvault = new DepositVault{salt: saltBytes}(_tokenAddress, address(this));

        depositvaults.push(newvault);
        vaultAddress.push(address(newvault));

        vaultOf[_tokenAddress] = address(newvault);

        nft.mint(msg.sender, address(newvault), _tokenAddress);

        emit VaultCreated(address(newvault), _tokenAddress, msg.sender);

        return address(newvault);
    }

    function getVaults() external view returns (address[] memory) {
        return vaultAddress;
    }
}

contract DepositVault {
    address public factory;
    IERC20 public token;
    uint256 public totalDeposits;

    mapping(address => uint256) public balances;

    constructor(address _tokenAddress, address _factory) {
        factory = _factory;
        token = IERC20(_tokenAddress);
    }

    function addLiquidity(uint256 _amount) external {
        token.transferFrom(msg.sender, address(this), _amount);
        balances[msg.sender] += _amount;
        totalDeposits += _amount;
    }

    function getBalances() external view returns (uint ) {
        return balances[msg.sender];
    }
}
