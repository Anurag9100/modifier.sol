// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

contract structSample {

    address public Simplilearn;

    constructor() {
        Simplilearn = msg.sender;
    }

    modifier onlySimplilearn() {
        require(msg.sender == Simplilearn,"Not authorized");
        _;
    }

    struct Learner {
        string name;
        uint8 age;
    }

    mapping(uint8 => Learner) public learners;

    function setLearnerDetails(
        uint8 _key,
        string memory _name,
        uint8 _age
    ) public onlySimplilearn {
        learners[_key].name = _name;
        learners[_key].age = _age;
    }

    function getLearnerDetails(uint8 _key)
        public
        view
        returns (string memory, uint8)
    {
        return (learners[_key].name, learners[_key].age);
    }
}