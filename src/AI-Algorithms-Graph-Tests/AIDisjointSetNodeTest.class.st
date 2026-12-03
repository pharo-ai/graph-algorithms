"
I test the behaviour of AIDisjointSetNode: make-set, find with path compression and union by rank.
"
Class {
	#name : 'AIDisjointSetNodeTest',
	#superclass : 'TestCase',
	#instVars : [
		'a',
		'b',
		'c',
		'd'
	],
	#category : 'AI-Algorithms-Graph-Tests-Minimum Spanning Tree Tests',
	#package : 'AI-Algorithms-Graph-Tests',
	#tag : 'Minimum Spanning Tree Tests'
}

{ #category : 'running' }
AIDisjointSetNodeTest >> setUp [

	super setUp.
	a := AIDisjointSetNode new.
	b := AIDisjointSetNode new.
	c := AIDisjointSetNode new.
	d := AIDisjointSetNode new
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testFindCompressesPath [

	| leaf |
	"Build the chain a <- b <- c <- d by hand, without union"
	b parent: a.
	c parent: b.
	d parent: c.
	leaf := d.
	self assert: leaf find equals: a.
	"After find, every node on the path points directly to the root"
	self assert: d parent equals: a.
	self assert: c parent equals: a.
	self assert: b parent equals: a
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testMakeSet [

	self assert: a parent equals: a.
	self assert: a rank equals: 0.
	self assert: a find equals: a
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testRankIsBoundedByLogOfSize [

	| nodes levels size |
	levels := 10.
	size := 1 bitShift: levels. "1024"

	"Join 1024 singletons one by one into the same growing component.
	Each singleton has rank 0, so it goes under the rank 1 root, and the root rank stays 1."
	nodes := (1 to: size) collect: [ :i | AIDisjointSetNode new ].
	nodes allButFirst do: [ :node | nodes first union: node ].
	self assert: nodes first find rank equals: 1.
	self assert: (nodes allSatisfy: [ :node | node find = nodes first find ]).

	"Join components pairwise (1+1, 2+2, 4+4 ...): the rank grows by one per doubling, i.e. log2(size)"
	nodes := (1 to: size) collect: [ :i | AIDisjointSetNode new ].
	1 to: levels do: [ :level |
		| step |
		step := 1 bitShift: level.
		1 to: size by: step do: [ :i | (nodes at: i) union: (nodes at: i + (step // 2)) ] ].
	self assert: nodes first find rank equals: levels
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testUnionAttachesShallowerTreeUnderDeeperRoot [

	| root |
	a union: b.
	root := a find.
	self assert: root rank equals: 1.
	"c is a singleton of rank 0: it goes under the rank 1 root, whose rank does not change"
	c union: a.
	self assert: c find equals: root.
	self assert: c parent equals: root.
	self assert: root rank equals: 1.
	"Same from the other side: the deeper tree keeps its root"
	a union: d.
	self assert: d find equals: root.
	self assert: d parent equals: root.
	self assert: root rank equals: 1
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testUnionJoinsComponents [

	self deny: a find equals: b find.
	a union: b.
	self assert: a find equals: b find.
	self deny: a find equals: c find
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testUnionOfEqualRanksIncrementsRank [

	a union: b.
	c union: d.
	self assert: a find rank equals: 1.
	self assert: c find rank equals: 1.
	a union: c.
	self assert: a find rank equals: 2.
	self assert: (a find = b find and: [ b find = c find and: [ c find = d find ] ])
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testUnionReturnsReceiver [

	"Union of two separate components"
	self assert: (a union: b) equals: a.
	"Union within the same component (early return)"
	self assert: (a union: b) equals: a
]

{ #category : 'tests' }
AIDisjointSetNodeTest >> testUnionWithinSameComponentIsNoOp [

	| root |
	a union: b.
	root := a find.
	a union: b.
	b union: a.
	self assert: a find equals: root.
	self assert: root rank equals: 1
]
