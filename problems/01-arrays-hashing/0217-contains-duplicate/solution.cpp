// 217. Contains Duplicate (Easy)
// https://leetcode.com/problems/contains-duplicate/
// NeetCode 150 - Arrays & Hashing
//
// Submit only the `class Solution` block on LeetCode.
#include "lc.hpp"

class Solution {
public:
    bool hasDuplicate(vector<int>& nums) {
        
    std::unordered_set<int> seen;
        for (int num : nums) {
            if (seen.find(num) != seen.end()) {
                return true;  // Duplicate found
            }
            seen.insert(num);
        }
        return false;  // No duplicates found
    }
};

int main() {
    [[maybe_unused]] Solution s;

    vector<int> a = {1, 2, 3, 1};
    vector<int> b = {1, 2, 3, 4};
    vector<int> c = {1, 1, 1, 3, 3, 4, 3, 2, 4, 2};
    vector<int> one = {7};

    check("example 1", s.hasDuplicate(a), true);
    check("example 2", s.hasDuplicate(b), false);
    check("example 3", s.hasDuplicate(c), true);
    check("single element", s.hasDuplicate(one), false);

    return summary();
}
