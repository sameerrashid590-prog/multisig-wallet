// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {

    address[] public owners;

    mapping(address => bool) public isOwner;

    uint256 public requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bool executed;
        uint256 approvalCount;
    }

    Transaction[] public transactions;

    mapping(uint256 => mapping(address => bool)) public approved;

    event Deposit(address indexed sender, uint256 amount);

    event SubmitTransaction(
        uint256 indexed txId,
        address indexed to,
        uint256 value
    );

    event ApproveTransaction(
        address indexed owner,
        uint256 indexed txId
    );

    event RevokeApproval(
        address indexed owner,
        uint256 indexed txId
    );

    event ExecuteTransaction(uint256 indexed txId);

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not an owner");
        _;
    }

    constructor(
        address[] memory _owners,
        uint256 _required
    ) {
        require(_owners.length > 0, "No owners");

        require(
            _required > 0 && _required <= _owners.length,
            "Invalid requirement"
        );

        for (uint256 i = 0; i < _owners.length; i++) {

            address owner = _owners[i];

            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Duplicate owner");

            isOwner[owner] = true;
            owners.push(owner);
        }

        requiredApprovals = _required;
    }

    receive() external payable {
        emit Deposit(msg.sender, msg.value);
    }

    function submitTransaction(
        address _to,
        uint256 _value
    ) public onlyOwner {

        require(_to != address(0), "Invalid recipient");
        require(_value > 0, "Invalid amount");

        transactions.push(
            Transaction({
                to: _to,
                value: _value,
                executed: false,
                approvalCount: 0
            })
        );

        emit SubmitTransaction(
            transactions.length - 1,
            _to,
            _value
        );
    }

    function approveTransaction(
        uint256 _txId
    ) public onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction does not exist"
        );

        Transaction storage transaction =
            transactions[_txId];

        require(
            !transaction.executed,
            "Already executed"
        );

        require(
            !approved[_txId][msg.sender],
            "Already approved"
        );

        approved[_txId][msg.sender] = true;

        transaction.approvalCount++;

        emit ApproveTransaction(msg.sender, _txId);
    }

    function revokeApproval(
        uint256 _txId
    ) public onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction does not exist"
        );

        Transaction storage transaction =
            transactions[_txId];

        require(
            !transaction.executed,
            "Already executed"
        );

        require(
            approved[_txId][msg.sender],
            "Not approved yet"
        );

        approved[_txId][msg.sender] = false;

        transaction.approvalCount--;

        emit RevokeApproval(msg.sender, _txId);
    }

    function executeTransaction(
        uint256 _txId
    ) public onlyOwner {

        require(
            _txId < transactions.length,
            "Transaction does not exist"
        );

        Transaction storage transaction =
            transactions[_txId];

        require(
            !transaction.executed,
            "Already executed"
        );

        require(
            transaction.approvalCount >= requiredApprovals,
            "Not enough approvals"
        );

        require(
            address(this).balance >= transaction.value,
            "Insufficient balance"
        );

        transaction.executed = true;

        (bool success,) = transaction.to.call{
            value: transaction.value
        }("");

        require(success, "Transfer failed");

        emit ExecuteTransaction(_txId);
    }

    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function getTransactionCount()
        external view returns (uint256)
    {
        return transactions.length;
    }

    function getOwners()
        external view returns (address[] memory)
    {
        return owners;
    }
}
