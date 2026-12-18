// lc.hpp - shared helpers for running LeetCode solutions locally.
//
// Gives you what LeetCode's environment gives you (all std headers,
// `using namespace std`, ListNode, TreeNode) plus a tiny test harness:
//
//   check("example 1", s.twoSum(nums, 9), {0, 1});      // exact match
//   checkAnyOrder("ex 2", s.subsets(nums), {{}, {1}});  // outer order ignored
//   ListNode* head = makeList({1, 2, 3});
//   TreeNode* root = makeTree({3, 9, 20, null, null, 15, 7});
//   return summary();                                   // prints "N/M passed"
//
// Only copy the `class Solution` part into LeetCode, never this header.
#pragma once

#include <algorithm>
#include <array>
#include <bitset>
#include <climits>
#include <cmath>
#include <cstdint>
#include <deque>
#include <functional>
#include <iostream>
#include <list>
#include <map>
#include <numeric>
#include <optional>
#include <queue>
#include <set>
#include <sstream>
#include <stack>
#include <string>
#include <tuple>
#include <type_traits>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>

using namespace std;

// ---- LeetCode's standard node types (identical to the ones on the site) ----

struct ListNode {
    int val;
    ListNode* next;
    ListNode() : val(0), next(nullptr) {}
    ListNode(int x) : val(x), next(nullptr) {}
    ListNode(int x, ListNode* next) : val(x), next(next) {}
};

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode() : val(0), left(nullptr), right(nullptr) {}
    TreeNode(int x) : val(x), left(nullptr), right(nullptr) {}
    TreeNode(int x, TreeNode* left, TreeNode* right) : val(x), left(left), right(right) {}
};

namespace lc {

// Use `null` in tree literals, like LeetCode's [3,9,20,null,null,15,7].
inline constexpr std::nullopt_t null = std::nullopt;

// ---- Builders / converters (test code only; nodes are leaked on purpose) ----

inline ListNode* makeList(const std::vector<int>& vals) {
    ListNode dummy;
    ListNode* tail = &dummy;
    for (int v : vals) tail = tail->next = new ListNode(v);
    return dummy.next;
}

inline std::vector<int> toVector(const ListNode* head) {
    std::vector<int> out;
    for (; head; head = head->next) out.push_back(head->val);
    return out;
}

// Level-order (BFS) input, same format as LeetCode's tree inputs.
inline TreeNode* makeTree(const std::vector<std::optional<int>>& vals) {
    if (vals.empty() || !vals[0]) return nullptr;
    TreeNode* root = new TreeNode(*vals[0]);
    std::queue<TreeNode*> q;
    q.push(root);
    std::size_t i = 1;
    while (!q.empty() && i < vals.size()) {
        TreeNode* node = q.front();
        q.pop();
        if (i < vals.size() && vals[i]) q.push(node->left = new TreeNode(*vals[i]));
        ++i;
        if (i < vals.size() && vals[i]) q.push(node->right = new TreeNode(*vals[i]));
        ++i;
    }
    return root;
}

// Level-order output with trailing nulls trimmed (LeetCode's format).
inline std::vector<std::optional<int>> toLevelOrder(const TreeNode* root) {
    std::vector<std::optional<int>> out;
    std::queue<const TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        const TreeNode* node = q.front();
        q.pop();
        if (!node) {
            out.push_back(std::nullopt);
            continue;
        }
        out.push_back(node->val);
        q.push(node->left);
        q.push(node->right);
    }
    while (!out.empty() && !out.back()) out.pop_back();
    return out;
}

// ---- Pretty printing (declarations first so nested containers resolve) ----

inline std::string show(const std::string& s);
inline std::string show(const char* s);
inline std::string show(char c);
inline std::string show(bool b);
template <class T>
    requires std::is_arithmetic_v<T>
std::string show(T v);
template <class T>
std::string show(const std::optional<T>& o);
template <class A, class B>
std::string show(const std::pair<A, B>& p);
template <class T>
std::string show(const std::vector<T>& v);

inline std::string show(const std::string& s) { return "\"" + s + "\""; }
inline std::string show(const char* s) { return show(std::string(s)); }
inline std::string show(char c) { return std::string("'") + c + "'"; }
inline std::string show(bool b) { return b ? "true" : "false"; }

template <class T>
    requires std::is_arithmetic_v<T>
std::string show(T v) {
    std::ostringstream os;
    os << v;
    return os.str();
}

template <class T>
std::string show(const std::optional<T>& o) {
    return o ? show(*o) : "null";
}

template <class A, class B>
std::string show(const std::pair<A, B>& p) {
    return "(" + show(p.first) + ", " + show(p.second) + ")";
}

template <class T>
std::string show(const std::vector<T>& v) {
    std::string s = "[";
    for (std::size_t i = 0; i < v.size(); ++i) {
        if (i) s += ",";
        s += show(static_cast<T>(v[i]));
    }
    return s + "]";
}

// ---- Test harness ----

struct Stats {
    int total = 0;
    int failed = 0;
};
inline Stats& stats() {
    static Stats s;
    return s;
}

template <class T>
bool equalish(const T& a, const T& b) {
    if constexpr (std::is_floating_point_v<T>)
        return std::fabs(a - b) <= 1e-5 * std::max<T>(1, std::fabs(b));
    else
        return a == b;
}

// `expected` takes the same type as `actual`, so brace literals like {0, 1} work.
template <class T>
void check(const std::string& name, const T& actual, const std::type_identity_t<T>& expected) {
    ++stats().total;
    if (equalish(actual, expected)) {
        std::cout << "  PASS  " << name << "\n";
    } else {
        ++stats().failed;
        std::cout << "  FAIL  " << name << "\n"
                  << "        expected: " << show(expected) << "\n"
                  << "        actual:   " << show(actual) << "\n";
    }
}

// For "return the answer in any order" problems. Sorts the outer vector
// only; sort inner vectors yourself if their order doesn't matter either.
template <class T>
void checkAnyOrder(const std::string& name, std::vector<T> actual, std::vector<T> expected) {
    std::sort(actual.begin(), actual.end());
    std::sort(expected.begin(), expected.end());
    check(name, actual, expected);
}

// Print the result line; return it from main so a failing run exits non-zero.
inline int summary() {
    const Stats& s = stats();
    std::cout << "\n" << (s.total - s.failed) << "/" << s.total << " passed";
    if (s.total == 0) std::cout << "  (no checks yet - add some in main)";
    std::cout << "\n";
    return s.failed == 0 ? 0 : 1;
}

}  // namespace lc

using namespace lc;
