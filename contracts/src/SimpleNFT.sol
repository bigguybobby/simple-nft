// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SimpleNFT — Minimal ERC721 with on-chain metadata
contract SimpleNFT {
    string public name;
    string public symbol;
    address public owner;

    uint256 public totalSupply;
    mapping(uint256 => address) public ownerOf;
    mapping(address => uint256) public balanceOf;
    mapping(uint256 => address) public getApproved;
    mapping(address => mapping(address => bool)) public isApprovedForAll;
    mapping(uint256 => string) public tokenURI;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    modifier onlyOwner() { require(msg.sender == owner, "not owner"); _; }

    constructor(string memory _name, string memory _symbol) {
        name = _name;
        symbol = _symbol;
        owner = msg.sender;
    }

    function mint(address _to, string calldata _uri) external onlyOwner returns (uint256 tokenId) {
        require(_to != address(0), "zero address");
        tokenId = totalSupply++;
        ownerOf[tokenId] = _to;
        balanceOf[_to]++;
        tokenURI[tokenId] = _uri;
        emit Transfer(address(0), _to, tokenId);
    }

    function transferFrom(address _from, address _to, uint256 _tokenId) external {
        require(_to != address(0), "zero address");
        require(ownerOf[_tokenId] == _from, "not owner");
        require(
            msg.sender == _from || 
            msg.sender == getApproved[_tokenId] || 
            isApprovedForAll[_from][msg.sender],
            "not authorized"
        );
        balanceOf[_from]--;
        balanceOf[_to]++;
        ownerOf[_tokenId] = _to;
        delete getApproved[_tokenId];
        emit Transfer(_from, _to, _tokenId);
    }

    function approve(address _to, uint256 _tokenId) external {
        address tokenOwner = ownerOf[_tokenId];
        require(msg.sender == tokenOwner || isApprovedForAll[tokenOwner][msg.sender], "not authorized");
        getApproved[_tokenId] = _to;
        emit Approval(tokenOwner, _to, _tokenId);
    }

    function setApprovalForAll(address _operator, bool _approved) external {
        isApprovedForAll[msg.sender][_operator] = _approved;
        emit ApprovalForAll(msg.sender, _operator, _approved);
    }

    function transferOwnership(address _newOwner) external onlyOwner {
        require(_newOwner != address(0), "zero address");
        owner = _newOwner;
    }
}
