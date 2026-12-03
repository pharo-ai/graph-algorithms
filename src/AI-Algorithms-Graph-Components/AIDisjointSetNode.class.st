"
From wikipedia:
A disjoint-set data structure, also called a union–find data structure or merge–find set, is a data structure that stores a collection of disjoint (non-overlapping) sets. Equivalently, it stores a partition of a set into disjoint subsets. It provides operations for adding new sets, merging sets (replacing them by their union), and finding a representative member of a set. The last operation allows to find out efficiently if any two elements are in the same or different sets. 

I am used by the Kruskal's algorithm to find cycles in a graph with a constant time.
When you call the method `find`, basically I path compress the nodes to make all the nodes in the same component point to the same parent.
When you call the method `union:`, I use union by rank: the root of the shallower tree is attached under the root of the deeper tree, so no tree ever gets deeper than log(n). Both heuristics together give the amortized time complexities below for my operations `find` and `union:` (that calls `find` twice):
Space:		O(n)	
Search:	O(α(n))
Merge:		O(α(n))
α = Inverse of Ackermann function, less than 5 for any practical input size n.

Therefore, the `find` and `union` operations will eventually take a time complexity of O(1). 
"
Class {
	#name : 'AIDisjointSetNode',
	#superclass : 'AIGraphNode',
	#instVars : [
		'parent',
		'rank'
	],
	#category : 'AI-Algorithms-Graph-Components-Nodes',
	#package : 'AI-Algorithms-Graph-Components',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
AIDisjointSetNode >> find [

	| root next node |
	"Find the root of the component"
	node := self.
	root := node.
	[ root = root parent ] whileFalse: [ root := root parent ].

	"Compress the path leading back to the root.
	This is the path compression operation that gives the linear amortized time complexity"
	[ node = root ] whileFalse: [
		next := node parent.
		node parent: root.
		node := next ].

	"Return the root of the component"
	^ root
]

{ #category : 'initialization' }
AIDisjointSetNode >> initialize [

	super initialize.
	self makeSet
]

{ #category : 'accessing' }
AIDisjointSetNode >> label [

	^ 'DSN '
]

{ #category : 'initialization' }
AIDisjointSetNode >> makeSet [

	parent := self.
	rank := 0
]

{ #category : 'private - accessing' }
AIDisjointSetNode >> parent [

	^ parent
]

{ #category : 'private - accessing' }
AIDisjointSetNode >> parent: anObject [

	parent := anObject
]

{ #category : 'private - accessing' }
AIDisjointSetNode >> rank [
	"Upper bound of the height of the tree rooted at me. Only meaningful for roots."

	^ rank
]

{ #category : 'private - accessing' }
AIDisjointSetNode >> rank: anInteger [

	rank := anInteger
]

{ #category : 'accessing' }
AIDisjointSetNode >> union: aDSNode [

	| root1 root2 |
	root1 := self find.
	root2 := aDSNode find.
	"The nodes already belong to the same component"
	root1 = root2 ifTrue: [ ^ self ].
	"Union by rank: attach the root of the shallower tree under the root of the deeper one.
	The rank of the deeper root does not change, so the tree does not get deeper."
	root1 rank < root2 rank ifTrue: [
		root1 parent: root2.
		^ self ].
	root2 rank < root1 rank ifTrue: [
		root2 parent: root1.
		^ self ].
	"Same rank: either root can be the new root, and its rank grows by one."
	root2 parent: root1.
	root1 rank: root1 rank + 1
]
