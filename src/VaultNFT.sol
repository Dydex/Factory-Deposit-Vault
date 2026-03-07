// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "./interfaces/IERC20.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract VaultNFT is ERC721, Ownable {
    struct metaData {
        address tokenAddress;
        address vaultAddress;
    }

    uint256 public tokenCount;

    mapping(uint256 => metaData) public vaultOf;

    constructor(address _factory) ERC721("VaultNFT", "VNFT") Ownable(_factory) {}

    function mint(address _to, address _vaultAddress, address tokenAddress) public onlyOwner returns (uint256) {
        uint256 tokenId = tokenCount + 1;
        _safeMint(_to, tokenId);
        tokenCount = tokenId;

        vaultOf[tokenId] = metaData(tokenAddress, _vaultAddress); 

        return tokenId;
    }

    function tokenURI(uint256 _tokenId) public view override returns (string memory) {

        metaData memory data = vaultOf[_tokenId];

        IERC20 token = IERC20(data.tokenAddress);

        string memory tokenName = token.name();
        string memory tokenSymbol = token.symbol();
        
        address vaultAddress = data.vaultAddress;
        uint vaultBalance = token.balanceOf(data.vaultAddress);


        string memory uri = Base64.encode(
            bytes(
                string(
                    abi.encodePacked(
                        '{"name": "',
                        tokenName,
                        " Vault NFT #",
                        Strings.toString(_tokenId),
                        '",',
                        '"description": "Vault ownership NFT",',
                        '"image": "data:image/svg+xml;base64,',
                        Base64.encode(bytes(SVGImage(tokenName, tokenSymbol, vaultAddress, vaultBalance))),
                        '"}'
                    )
                )
            )
        );

        return string(abi.encodePacked("data:application/json;base64,", uri));
    }

    function SVGImage(
    string memory tokenName,
    string memory tokenSymbol,
    address vaultAddress,
    uint vaultBalance
) internal pure returns (string memory) {

    string memory vaultAddr = Strings.toHexString(uint160(vaultAddress), 20);

    return string(
        abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400">',

            // Gradient background
            '<defs>',
            '<linearGradient id="bgGradient" x1="0%" y1="0%" x2="100%" y2="100%">',
            '<stop offset="0%" stop-color="#0f1117"/>',
            '<stop offset="100%" stop-color="#1a1f2b"/>',
            '</linearGradient>',
            '</defs>',

            // Background rectangle
            '<rect width="100%" height="100%" fill="url(#bgGradient)" rx="20" ry="20"/>',

            // Token name
            '<text x="50%" y="60" text-anchor="middle" fill="#FFD700" font-size="24" font-weight="bold" font-family="sans-serif">',
            tokenName,
            " Vault",
            '</text>',

            // Symbol badge
            '<circle cx="50%" cy="100" r="16" fill="#4CAF50"/>',
            '<text x="50%" y="105" text-anchor="middle" fill="white" font-size="12" font-family="sans-serif">',
            tokenSymbol,
            '</text>',

            // Balance panel
            '<rect x="40" y="130" width="320" height="40" fill="#222831" rx="8" ry="8"/>',
            '<text x="50%" y="158" text-anchor="middle" fill="#00ADB5" font-size="16" font-family="monospace">',
            "Balance: ", Strings.toString(vaultBalance),
            '</text>',

            // Vault Address panel
            '<rect x="40" y="190" width="320" height="60" fill="#222831" rx="8" ry="8"/>',
            '<text x="50%" y="215" text-anchor="middle" fill="#FFFFFF" font-size="14" font-family="monospace">',
            "Vault Address:",
            '</text>',
            '<text x="50%" y="235" text-anchor="middle" fill="#FF5722" font-size="12" font-family="monospace">',
            vaultAddr,
            '</text>',

            // Footer / signature
            '<text x="50%" y="380" text-anchor="middle" fill="#AAAAAA" font-size="10" font-family="sans-serif">',
            "VaultNFT on-chain",
            '</text>',

            '</svg>'
        )
    );
}
}
