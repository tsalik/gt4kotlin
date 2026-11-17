Class {
	#name : 'GtSmaCCKotlinImporter',
	#superclass : 'KotlinNodeNodeVisitor',
	#instVars : [
		'baseDirectory',
		'model',
		'asts',
		'folders',
		'rootNamespaces',
		'scopeStack',
		'declaredTypeReferences',
		'superTypeReferences',
		'currentFile',
		'annotationTypeReferences',
		'invocationReceivers',
		'methodsByName',
		'exclusionPatterns'
	],
	#category : 'Gt4Kotlin',
	#package : 'Gt4Kotlin'
}

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> addMethodSignature: method [
	method
		signature: (String
				streamContents: [ :stream | 
					stream << method name << '('.
					method parameters
						do: [ :each | stream << (each declaredType ifNil: [ each name ] ifNotNil: [ :t | t name ]) ]
						separatedBy: [ stream << ', ' ].
					stream << ')' ])
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> addMethodSignatures [
	model allFunctions
		do: [ :each | self addMethodSignature: each ]
		displayingProgress: 'Adding function signatures'.
	model allModelMethods
		do: [ :each | self addMethodSignature: each ]
		displayingProgress: 'Adding method signatures'
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> addModifiers: aCollection to: anEntity [
	aCollection
		do: [ :each | 
			(each isKindOf: KotlinModifierNode)
				ifTrue: [ anEntity addModifier: each name source asSymbol ] ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> annotationTypeNamed: aString importedBy: anImportNode [
	^ (self
		ensureNamespaceFromNames: (anImportNode path names allButLast collect: [ :each | each source ]))
		ifNil: [ self unknownAnnotationTypeNamed: aString ]
		ifNotNil: [ :namespace | self annotationTypeNamed: aString inNamespace: namespace ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> annotationTypeNamed: aString inNamespace: aNamespace [
	^ aNamespace children
		detect: [ :each | each name = aString and: [ each isKindOf: FAMIXAnnotationType ] ]
		ifNone: [ self createAnnotationType: aString in: aNamespace ]
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> assignScope: aModelObject around: aBlock [
	scopeStack addLast: aModelObject.
	^ aBlock ensure: [ scopeStack removeLast ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> baseDirectory: anObject [
	baseDirectory := anObject asFileReference.
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> buildDefaultImportedTypes [
	self defaultImportedTypeNames
		do: [ :each | 
			| namespace |
			namespace := self ensureNamespaceFromNames: each key.
			each value do: [ :name | self createUnknownType: name in: namespace ] ].
	self defaultImportedAnnotationTypeNames
		do: [ :each | 
			| namespace |
			namespace := self ensureNamespaceFromNames: each key.
			each value do: [ :name | self createAnnotationType: name in: namespace ] ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> buildKotlinModel [
	model := MooseModel new.
	model sourceLanguage: FAMIXKotlinSourceLanguage new.
	model rootFolder: baseDirectory.
	model name: baseDirectory basenameWithoutExtension.
	self buildDefaultImportedTypes.
	self kotlinAstsDo: [:each | self accept: each].
	self resolveDeclaredTypeReferences.
	self resolveSuperTypeReferences.
	self resolveAnnotationTypeReferences.
	self addMethodSignatures.
	self resolveInvocationCandidates.
	^ model
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> calleeOf: aPostfixExpression [
	"The parser attaches a call suffix to a preceding return expression:
        `return greeting()` becomes (return greeting)(), and `return (x)` becomes (return)(x).
        Unwrap the return; a bare return has no callee."

	| callee |
	callee := aPostfixExpression expression.
	(callee isKindOf: KotlinReturnExpressionNode)
		ifTrue: [ callee := callee value ].
	^ callee
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> candidatesFor: anInvocation [
	"Methods named like the invocation in the receiver's declared type.
	When the receiver is an attribute whose type Kotlin infers (no declared type),
	fall back to every model method with that name."

	(self receiverTypeOf: anInvocation)
		ifNotNil: [ :type | ^ type methods select: [ :each | each name = anInvocation signature ] ].
	(self receiverAttributeOf: anInvocation)
		ifNotNil: [ :attribute | attribute declaredType ifNil: [ ^ self methodsNamed: anInvocation signature ] ].
	^ #()
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> createAnnotationType: aString in: aNamespace [
	^ FAMIXAnnotationType new
		name: aString;
		isStub: true;
		mooseModel: model;
		container: aNamespace;
		yourself
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> createClassOrInterfaceFrom: aClassDeclarationNode in: aContainer [
	| class |
	class := FAMIXClass new
			name: aClassDeclarationNode name source;
			mooseModel: model;
			container: aContainer;
			sourceAnchor: (self sourceAnchorFrom: aClassDeclarationNode);
			isInterface: aClassDeclarationNode interfaceToken isNotNil;
			yourself.
	currentFile addEntity: class.
	class propertyNamed: #ast put: aClassDeclarationNode.
	^ class
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> createObjectFrom: anObjectNode in: aContainer [
	| class |
	class := GtKotlinObject new
			name: (anObjectNode name
					ifNotNil: [ :nameToken | nameToken source ]
					ifNil: [ 'Companion' ]);
			mooseModel: model;
			container: aContainer;
			sourceAnchor: (self sourceAnchorFrom: anObjectNode);
			yourself.
	currentFile addEntity: class.
	class propertyNamed: #ast put: anObjectNode.
	^ class
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> createUnknownType: aString in: aNamespace [
	^ FAMIXType new
		name: aString;
		isStub: true;
		mooseModel: model;
		container: aNamespace;
		yourself
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> currentScope [
	^ scopeStack ifEmpty: [ nil ] ifNotEmpty: [ :stack | stack last ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> defaultImportedAnnotationTypeNamed: aString [
	self defaultImportedNamespaces
		do: [ :each | 
			(each children
				detect: [ :child | child name = aString and: [ child isKindOf: FAMIXAnnotationType ] ]
				ifNone: [ nil ]) ifNotNil: [ :type | ^ type ] ].
	^ nil
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> defaultImportedAnnotationTypeNames [
	^ {#('kotlin')
			-> #('BuilderInference' 'ConsistentCopyVisibility' 'ContextFunctionTypeParams' 'Deprecated' 'DeprecatedSinceKotlin' 'DslMarker' 'ExperimentalContextParameters' 'ExperimentalMultiplatform' 'ExperimentalStdlibApi' 'ExperimentalSubclassOptIn' 'ExperimentalUnsignedTypes' 'ExperimentalVersionOverloading' 'ExposedCopyVisibility' 'ExtensionFunctionType' 'IgnorableReturnValue' 'IntroducedAt' 'MustUseReturnValues' 'OptIn' 'OptionalExpectation' 'OverloadResolutionByLambdaReturnType' 'ParameterName' 'PublishedApi' 'ReplaceWith' 'RequiresOptIn' 'SinceKotlin' 'SubclassOptInRequired' 'Suppress' 'Throws' 'UnsafeVariance')}
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> defaultImportedNamespaces [
	^ self defaultImportedTypeNames
		collect: [ :each | self ensureNamespaceFromNames: each key ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> defaultImportedTypeNamed: aString [
	self defaultImportedNamespaces
		do: [ :each | 
			(self
				typeNamed: aString
				inNamespace: each
				ifNone: [ nil ]) ifNotNil: [ :type | ^ type ] ].
	^ nil
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> defaultImportedTypeNames [
	^ {#('kotlin')
			-> #('Annotation' 'Any' 'ArithmeticException' 'Array' 'AssertionError' 'AutoCloseable' 'Boolean' 'BooleanArray' 'Byte' 'ByteArray' 'Char' 'CharArray' 'CharSequence' 'ClassCastException' 'Comparable' 'Comparator' 'ConcurrentModificationException' 'DeepRecursiveFunction' 'DeepRecursiveScope' 'DeprecationLevel' 'Double' 'DoubleArray' 'Enum' 'Error' 'Exception' 'Float' 'FloatArray' 'Function' 'IllegalArgumentException' 'IllegalStateException' 'IndexOutOfBoundsException' 'Int' 'IntArray' 'KotlinVersion' 'Lazy' 'LazyThreadSafetyMode' 'Long' 'LongArray' 'NoSuchElementException' 'Nothing' 'NotImplementedError' 'NoWhenBranchMatchedException' 'NullPointerException' 'Number' 'NumberFormatException' 'Pair' 'Result' 'RuntimeException' 'Short' 'ShortArray' 'String' 'Throwable' 'Triple' 'UByte' 'UByteArray' 'UInt' 'UIntArray' 'ULong' 'ULongArray' 'UninitializedPropertyAccessException' 'Unit' 'UnsupportedOperationException' 'UShort' 'UShortArray').
		#('kotlin' 'annotation') -> #('AnnotationRetention' 'AnnotationTarget').
		#('kotlin' 'collections')
			-> #('AbstractCollection' 'AbstractIterator' 'AbstractList' 'AbstractMap' 'AbstractMutableCollection' 'AbstractMutableList' 'AbstractMutableMap' 'AbstractMutableSet' 'AbstractSet' 'ArrayDeque' 'ArrayList' 'BooleanIterator' 'ByteIterator' 'CharIterator' 'Collection' 'DoubleIterator' 'FloatIterator' 'Grouping' 'HashMap' 'HashSet' 'IndexedValue' 'IntIterator' 'Iterable' 'Iterator' 'LinkedHashMap' 'LinkedHashSet' 'List' 'ListIterator' 'LongIterator' 'Map' 'MutableCollection' 'MutableIterable' 'MutableIterator' 'MutableList' 'MutableListIterator' 'MutableMap' 'MutableSet' 'RandomAccess' 'Set' 'ShortIterator').
		#('kotlin' 'ranges')
			-> #('CharProgression' 'CharRange' 'ClosedFloatingPointRange' 'ClosedRange' 'IntProgression' 'IntRange' 'LongProgression' 'LongRange' 'OpenEndRange' 'UIntProgression' 'UIntRange' 'ULongProgression' 'ULongRange').
		#('kotlin' 'sequences') -> #('Sequence' 'SequenceScope').
		#('kotlin' 'text')
			-> #('Appendable' 'CharacterCodingException' 'CharCategory' 'HexFormat' 'MatchGroup' 'MatchGroupCollection' 'MatchNamedGroupCollection' 'MatchResult' 'Regex' 'RegexOption' 'StringBuilder' 'Typography')}
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureAnnotationInstanceFrom: aSingleAnnotationNode in: anEntity [
	| typeNode instance |
	typeNode := self superTypeNodeFrom: aSingleAnnotationNode annotation annotation.
	instance := FAMIXAnnotationInstance new
			annotatedEntity: anEntity;
			sourceAnchor: (self sourceAnchorFrom: aSingleAnnotationNode);
			mooseModel: model;
			propertyNamed: #ast put: aSingleAnnotationNode;
			yourself.
	annotationTypeReferences
		add: {instance.
				typeNode source.
				aSingleAnnotationNode topParent.
				scopeStack first}.
	currentFile addEntity: instance.
	^ instance
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureAttributeNamed: aName typed: aTypeNode from: aNode in: aContainer [
	| attr |
	attr := FAMIXAttribute new
			name: aName;
			sourceAnchor: (self sourceAnchorFrom: aNode);
			parentType: aContainer;
			mooseModel: model;
			yourself.
	aTypeNode ifNotNil: [ self recordDeclaredType: aTypeNode of: attr ].
	self addModifiers: aNode modifiers to: attr.
	aNode valToken ifNotNil: [ attr isFinal: true ].
	currentFile addEntity: attr.
	^ attr
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureConstructorPropertyFrom: aClassParameter in: aContainer [
	^ self
		ensureAttributeNamed: aClassParameter name source
		typed: aClassParameter type
		from: aClassParameter
		in: aContainer
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> ensureFileFrom: aFileReference [
	| file anchor |
	file := FAMIXFile new.
	file name: aFileReference basename.
	anchor := FAMIXIndexedFileEntityAnchor
			file: file
			startPos: 1
			endPos: aFileReference contents size
			model: model.
	file sourceAnchor: anchor.
	(self ensureFolderNamed: aFileReference parent)
		ifNotNil: [ :folder | folder addChildFileSystemEntity: file ].
	model add: file.
	^ file
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> ensureFolderNamed: aDirectory [
	^ folders
		at: aDirectory pathString
		ifAbsentPut: [ | folder |
			folder := FAMIXFolder new.
			aDirectory = baseDirectory
				ifTrue: [ folder name: '.' ]
				ifFalse: [ folder name: aDirectory basename.
					(self ensureFolderNamed: aDirectory parent)
						ifNotNil: [ :outer | outer addChildFileSystemEntity: folder ] ].
			model add: folder.
			folder ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureFunctionFrom: aFunctionDeclarationNode in: aNamespace [
	| function |
	function := FAMIXFunction new
			name: aFunctionDeclarationNode name source;
			container: aNamespace;
			sourceAnchor: (self sourceAnchorFrom: aFunctionDeclarationNode);
			mooseModel: model;
			yourself.
	aFunctionDeclarationNode colonToken
		ifNil: [ function declaredType: (self defaultImportedTypeNamed: 'Unit') ]
		ifNotNil: [ self recordDeclaredType: aFunctionDeclarationNode types last of: function ].
	aFunctionDeclarationNode attributeNamed: #modelObject put: function.
	currentFile addEntity: function.
	^ function
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureGlobalVariableNamed: aName typed: aTypeNode from: aNode in: aContainer [
	| var |
	var := FAMIXGlobalVariable new
			name: aName;
			sourceAnchor: (self sourceAnchorFrom: aNode);
			parentScope: aContainer;
			mooseModel: model;
			yourself.
	aTypeNode ifNotNil: [ self recordDeclaredType: aTypeNode of: var ].
	currentFile addEntity: var.
	^ var
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureInitializerFrom: anAnonymousInitializer in: aClass [
	| method |
	method := FAMIXMethod new
			name: '$' , aClass name;
			parentType: aClass;
			sourceAnchor: (self sourceAnchorFrom: anAnonymousInitializer);
			mooseModel: model;
			yourself.
	currentFile addEntity: method.
	^ method
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureInvocationFrom: aPostfixExpression callee: aCalleeNode in: aBehavioralEntity [
	| invocation hasReceiver |
	invocation := FAMIXInvocation new
			sender: aBehavioralEntity;
			sourceAnchor: (self
					sourceAnchorStartingAt: (self startPositionWithoutReturn: aCalleeNode)
					endingAt: aPostfixExpression suffix stopPosition);
			mooseModel: model;
			yourself.
	hasReceiver := (aCalleeNode isKindOf: KotlinPostfixExpressionNode)
			and: [ aCalleeNode suffix isKindOf: KotlinNavigationSuffixNode ].
	hasReceiver
		ifTrue: [ | receiverSource |
			receiverSource := self receiverSourceOf: aCalleeNode expression.
			invocationReceivers at: invocation put: receiverSource.
			invocation
				signature: aCalleeNode suffix member source;
				receiverSourceCode: receiverSource ]
		ifFalse: [ invocation signature: aCalleeNode source ].
	currentFile addEntity: invocation.
	^ invocation
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> ensureLocalVariableFrom: aPropertyNode declaration: aVariableDeclaration in: aMethod [
	| var declaredType |
	var := FAMIXLocalVariable new
			name: aVariableDeclaration name source;
			sourceAnchor: (self sourceAnchorFrom: aPropertyNode);
			parentBehaviouralEntity: aMethod;
			mooseModel: model;
			yourself.
	declaredType := aVariableDeclaration type.
	declaredType ifNotNil: [ self recordDeclaredType: declaredType of: var ].
	currentFile addEntity: var.
	^ var
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureMethodFrom: functionDeclarationNode in: aContainer [
	| method |
	method := FAMIXMethod new
			name: functionDeclarationNode name source;
			parentType: aContainer;
			sourceAnchor: (self sourceAnchorFrom: functionDeclarationNode);
			mooseModel: model;
			yourself.
	functionDeclarationNode colonToken
		ifNil: [ method declaredType: (self defaultImportedTypeNamed: 'Unit') ]
		ifNotNil: [ self recordDeclaredType: functionDeclarationNode types last of: method ].
	functionDeclarationNode attributeNamed: #modelObject put: method.
	currentFile addEntity: method.
	^ method
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> ensureNamespace: aString in: aNamespace [
	^ aNamespace childScopes
		detect: [ :each | each name = aString ]
		ifNone: [ model
				add: (FAMIXNamespace new
						name: aString;
						parentScope: aNamespace;
						yourself) ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> ensureNamespaceFromNames: aPackageNamesCollection [
	^ aPackageNamesCollection
		inject: nil
		into: [ :parentNamespace :each | 
			parentNamespace
				ifNil: [ self ensureRootNamespace: each ]
				ifNotNil: [ self ensureNamespace: each in: parentNamespace ] ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureParameterNamed: aName typed: aTypeNode from: aNode in: aBehaviouralEntity [
	| param |
	param := FAMIXParameter new
			name: aName;
			sourceAnchor: (self sourceAnchorFrom: aNode);
			belongsTo: aBehaviouralEntity;
			mooseModel: model;
			yourself.
	aTypeNode ifNotNil: [ self recordDeclaredType: aTypeNode of: param ].
	aNode attributeNamed: #modelObject put: param.
	currentFile addEntity: param.
	^ param
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensurePrimaryConstructorFrom: aClassDeclaration in: aContainer [
	^ aContainer methods
		detect: [ :each | each propertyNamed: #isPrimaryConstructor ifAbsent: [ false ] ]
		ifNone: [ | constructor |
			constructor := FAMIXMethod new
					name: aContainer name;
					parentType: aContainer;
					sourceAnchor: (FAMIXIndexedFileEntityAnchor
							file: currentFile
							startPos: (aClassDeclaration constructorToken
									ifNil: [ aClassDeclaration leftParen ]) startPosition
							endPos: aClassDeclaration rightParen stopPosition
							model: model);
					isConstructor: true;
					mooseModel: model;
					yourself.
			constructor propertyNamed: #isPrimaryConstructor put: true.
			currentFile addEntity: constructor.
			constructor ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensurePropertyFrom: aPropertyNode in: aContainer [
	^ self
		ensureAttributeNamed: aPropertyNode declaration name source
		typed: aPropertyNode declaration type
		from: aPropertyNode
		in: aContainer
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> ensureRootNamespace: aString [
	^ rootNamespaces
		at: aString
		ifAbsentPut: [ model
				add: (FAMIXNamespace new
						name: aString;
						yourself) ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> ensureSecondaryConstructorFrom: aSecondaryConstructor in: aClass [
	| constructor |
	constructor := FAMIXMethod new
			name: aClass name;
			parentType: aClass;
			sourceAnchor: (self sourceAnchorFrom: aSecondaryConstructor);
			isConstructor: true;
			mooseModel: model;
			yourself.
	currentFile addEntity: constructor.
	^ constructor
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> excluding: aCollectionOfPatterns [
	"Skip any file or directory whose basename matches one of these patterns
	(e.g. #('build' 'build-logic'))"

	exclusionPatterns := aCollectionOfPatterns
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> explicitlyImportedAnnotationTypeNamed: aString in: aFileNode [
	^ aFileNode imports
		detect: [ :import | 
			import star isNil
				and: [ (import alias ifNil: [ import path names last ]) source = aString ] ]
		ifFound: [ :import | self annotationTypeNamed: import path names last source importedBy: import ]
		ifNone: [ nil ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> explicitlyImportedTypeNamed: aString in: aFileNode [
	^ aFileNode imports
		detect: [ :import | 
			import star isNil
				and: [ (import alias ifNil: [ import path names last ]) source = aString ] ]
		ifFound: [ :import | self typeNamed: import path names last source importedBy: import ]
		ifNone: [ nil ]
]

{ #category : 'initialization' }
GtSmaCCKotlinImporter >> initialize [
	super initialize.
	scopeStack := OrderedCollection new.
	folders := Dictionary new.
	rootNamespaces := Dictionary new.
	declaredTypeReferences := OrderedCollection new.
	superTypeReferences := OrderedCollection new.
	annotationTypeReferences := OrderedCollection new.
	invocationReceivers := IdentityDictionary new.
	exclusionPatterns := #()
]

{ #category : 'testing' }
GtSmaCCKotlinImporter >> isExcluded: aFileReference [
	^ exclusionPatterns
		anySatisfy: [ :pattern | pattern match: aFileReference basename ]
]

{ #category : 'enumerating' }
GtSmaCCKotlinImporter >> kotlinAstsDo: aBlock [
	asts
		ifNil: [ | files |
			files := OrderedCollection new.
			self kotlinFilesIn: baseDirectory do: [ :each | files add: each ].
			asts := OrderedCollection new.
			files
				do: [ :each | asts add: (KotlinParser parseFileWithErrors: each) ]
				displayingProgress: [ :each | 'Parsing ' , each basename ] ].
	asts
		do: aBlock
		displayingProgress: [ :each | 
			'Importing '
				, (each filename ifNil: [ '' ] ifNotNil: [ :fn | fn asFileReference basename ]) ]
]

{ #category : 'enumerating' }
GtSmaCCKotlinImporter >> kotlinFilesIn: aDirectory do: aBlock [
	"Walk the tree, never entering an excluded directory."

	(aDirectory filesMatching: '*' , KotlinParser fileExtension)
		do: [ :each | (self isExcluded: each) ifFalse: [ aBlock value: each ] ].
	aDirectory directories
		do: [ :each | (self isExcluded: each) ifFalse: [ self kotlinFilesIn: each do: aBlock ] ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> lookupAnnotationTypeNamed: aString inFile: aFileNode namespace: aNamespace [
	(self explicitlyImportedAnnotationTypeNamed: aString in: aFileNode)
		ifNotNil: [ :type | ^ type ].
	(self defaultImportedAnnotationTypeNamed: aString) ifNotNil: [ :type | ^ type ].
	(self starImportedAnnotationTypeNamed: aString in: aFileNode)
		ifNotNil: [ :type | ^ type ].
	^ self unknownAnnotationTypeNamed: aString
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> lookupTypeNamed: aString inFile: aFileNode namespace: aNamespace [
	(self explicitlyImportedTypeNamed: aString in: aFileNode)
		ifNotNil: [ :type | ^ type ].
	(self
		typeNamed: aString
		inNamespace: aNamespace
		ifNone: [ nil ]) ifNotNil: [ :type | ^ type ].
	(self starImportedTypeNamed: aString in: aFileNode) ifNotNil: [ :type | ^ type ].
	(self defaultImportedTypeNamed: aString) ifNotNil: [ :type | ^ type ].
	^ self unknownTypeNamed: aString
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> methodsNamed: aString [
	"Model methods with that name, indexed on first use like FAMIXCPPImporter>>methodsNamed:.
	Called only after the visit, when every method is in the model."

	methodsByName
		ifNil: [ methodsByName := Dictionary new.
			model allModelMethods
				do: [ :each | (methodsByName at: each name ifAbsentPut: [ OrderedCollection new ]) add: each ] ].
	^ methodsByName at: aString ifAbsent: [ #() ]
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> receiverAttributeOf: anInvocation [
	| receiverName |
	receiverName := invocationReceivers at: anInvocation ifAbsent: [ ^ nil ].
	^ anInvocation sender parentType attributes
		detect: [ :each | each name = receiverName ]
		ifNone: [ nil ]
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> receiverSourceOf: aReceiverNode [
	^ (aReceiverNode completeSource
		copyFrom: (self startPositionWithoutReturn: aReceiverNode)
		to: aReceiverNode stopPosition) asString
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> receiverTypeOf: anInvocation [
	"Without a receiver, the call goes to the sender's own class (implicit this).
	With one, only an attribute of the sender's class is resolved, to its declared type."

	| senderType receiverName |
	senderType := anInvocation sender parentType.
	receiverName := invocationReceivers at: anInvocation ifAbsent: [ ^ senderType ].
	^ senderType attributes
		detect: [ :each | each name = receiverName ]
		ifFound: [ :attribute | attribute declaredType ]
		ifNone: [ nil ]
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> recordDeclaredType: aTypeNode of: anEntity [
	| typeName |
	"Until deciding how to model nullable and function types, I'll record the whole source for these two cases.
	The result will be nullables and function types will be recorded on the __UNKNOWN__ package"
	typeName := (aTypeNode isKindOf: KotlinUserTypeNode)
			ifTrue: [ aTypeNode segments last name source ]
			ifFalse: [ aTypeNode source ].
	^ declaredTypeReferences
		add: {anEntity.
				typeName.
				aTypeNode topParent.
				scopeStack first}
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> recordSuperTypesOf: aType from: aDeclarationNode [
	"Function-type supertypes such as `() -> T` (kotlin.FunctionN) and any other
	specifier superTypeNodeFrom: does not recognise are not recorded as inheritance."

	aDeclarationNode annotatedSpecifiers
		do: [ :each | 
			(self superTypeNodeFrom: each specifier)
				ifNotNil: [ :superTypeNode | 
					superTypeReferences
						add: {aType.
								superTypeNode source.
								aDeclarationNode topParent.
								scopeStack first.
								self sourceAnchorFrom: superTypeNode} ] ]
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> resolveAnnotationTypeReferences [
	annotationTypeReferences
		do: [ :each | 
			each first
				annotationType: (self
						lookupAnnotationTypeNamed: each second
						inFile: each third
						namespace: each fourth) ]
		displayingProgress: 'Resolving annotation types'
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> resolveDeclaredTypeReferences [
	declaredTypeReferences
		do: [ :each | 
			| modelEntity |
			modelEntity := each first.
			modelEntity
				declaredType: (self
						lookupTypeNamed: each second
						inFile: each third
						namespace: each fourth) ]
		displayingProgress: 'Resolving declared types'
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> resolveInvocationCandidates [
	model allInvocations
		do: [ :invocation | 
			(invocation sender notNil and: [ invocation sender isMethod ])
				ifTrue: [ (self candidatesFor: invocation) do: [ :each | invocation addCandidate: each ] ] ]
		displayingProgress: 'Resolving invocation candidates'
]

{ #category : 'resolving' }
GtSmaCCKotlinImporter >> resolveSuperTypeReferences [
	superTypeReferences
		do: [ :each | 
			model
				add: (FAMIXInheritance new
						subclass: each first;
						superclass: (self
								lookupTypeNamed: each second
								inFile: each third
								namespace: each fourth);
						sourceAnchor: each fifth;
						yourself) ]
		displayingProgress: 'Resolving super types'
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> sourceAnchorFrom: aNode [
	^ self sourceAnchorStartingAt: aNode startPosition endingAt: aNode stopPosition
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> sourceAnchorStartingAt: aStartPosition endingAt: aStopPosition [
	^ FAMIXIndexedFileEntityAnchor
		file: currentFile
		startPos: aStartPosition
		endPos: aStopPosition
		model: model
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> starImportedAnnotationTypeNamed: aString in: aFileNode [
	"Outside the model a star import doesn't tell which names it brings in.
	With a single star import we assume an unresolved annotation comes from it."

	| starImports |
	starImports := aFileNode imports select: [ :import | import star notNil ].
	starImports size = 1 ifFalse: [ ^ nil ].
	^ self
		annotationTypeNamed: aString
		inNamespace: (self
				ensureNamespaceFromNames: (starImports first path names collect: [ :each | each source ]))
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> starImportedTypeNamed: aString in: aFileNode [
	^ (aFileNode imports select: [ :import | import star notNil ])
		inject: nil
		into: [ :found :import | 
			found
				ifNil: [ self
						typeNamed: aString
						inNamespace: (self
								ensureNamespaceFromNames: (import path names collect: [ :each | each source ]))
						ifNone: [ nil ] ] ]
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> startPositionWithoutReturn: aNode [
	"The parser attaches a return to the innermost operand of a chain:
        `return greeter.formatter.greeting()` parses as (((return greeter).formatter).greeting)().
        A bare return has no operand: `return (x).f()` parses as (((return)(x)).f)(),
        so the expression starts at the suffix that follows the return.
        Answer where aNode starts once the return is skipped."

	| leftmost innermost |
	leftmost := aNode.
	[ leftmost isKindOf: KotlinPostfixExpressionNode ]
		whileTrue: [ innermost := leftmost.
			leftmost := leftmost expression ].
	(leftmost isKindOf: KotlinReturnExpressionNode)
		ifFalse: [ ^ aNode startPosition ].
	^ leftmost value
		ifNotNil: [ :value | value startPosition ]
		ifNil: [ innermost
				ifNil: [ aNode startPosition ]
				ifNotNil: [ innermost suffix startPosition ] ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> superTypeNodeFrom: aSpecifierNode [
	^ ((aSpecifierNode isKindOf: KotlinConstructorInvocationNode)
		or: [ aSpecifierNode isKindOf: KotlinExplicitDelegationNode ])
		ifTrue: [ aSpecifierNode type ]
		ifFalse: [ (aSpecifierNode isKindOf: KotlinUserTypeNode)
				ifTrue: [ aSpecifierNode ]
				ifFalse: [ nil ] ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> typeNamed: aString importedBy: anImportNode [
	^ (self
		ensureNamespaceFromNames: (anImportNode path names allButLast collect: [ :each | each source ]))
		ifNil: [ self unknownTypeNamed: aString ]
		ifNotNil: [ :namespace | 
			self
				typeNamed: aString
				inNamespace: namespace
				ifNone: [ self createUnknownType: aString in: namespace ] ]
]

{ #category : 'private' }
GtSmaCCKotlinImporter >> typeNamed: aString inNamespace: aNamespace ifNone: aBlock [
	aNamespace ifNil: [ ^ aBlock value ].
	^ aNamespace children
		detect: [ :each | each name = aString and: [ each isKindOf: FAMIXType ] ]
		ifNone: aBlock.
]

{ #category : 'importing' }
GtSmaCCKotlinImporter >> unknownAnnotationTypeNamed: aString [
	| unknown |
	unknown := self ensureRootNamespace: '__UNKNOWN__'.
	^ unknown children
		detect: [ :each | each name = aString and: [ each isKindOf: FAMIXAnnotationType ] ]
		ifNone: [ self createAnnotationType: aString in: unknown ]
]

{ #category : 'accessing' }
GtSmaCCKotlinImporter >> unknownTypeNamed: aString [
	| unknown |
	unknown := self ensureRootNamespace: '__UNKNOWN__'.
	^ self
		typeNamed: aString
		inNamespace: unknown
		ifNone: [ self createUnknownType: aString in: unknown ]
]

{ #category : 'vis' }
GtSmaCCKotlinImporter >> visitAnonymousInitializer: anAnonymousInitializer [
	| initializerMethod |
	initializerMethod := self ensureInitializerFrom: anAnonymousInitializer in: self currentScope.
	^ self assignScope: initializerMethod around: [ super visitAnonymousInitializer: anAnonymousInitializer]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitClassDeclaration: aClassDeclaration [
	| class |
	class := self
			createClassOrInterfaceFrom: aClassDeclaration
			in: self currentScope.
	self recordSuperTypesOf: class from: aClassDeclaration.
	^ self
		assignScope: class
		around: [ super visitClassDeclaration: aClassDeclaration ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitClassParameter: aClassParameter [
	| constructor |
	constructor := self ensurePrimaryConstructorFrom: aClassParameter parent in: self currentScope.
	self
		ensureParameterNamed: aClassParameter name source
		typed: aClassParameter type
		from: aClassParameter
		in: constructor.
	(aClassParameter valToken notNil or: [ aClassParameter varToken notNil ])
		ifTrue: [ self ensureConstructorPropertyFrom: aClassParameter in: self currentScope ].
	^ super visitClassParameter: aClassParameter
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitCompanionObject: aCompanionObject [
	| object |
	object := self createObjectFrom: aCompanionObject in: self currentScope.
	self recordSuperTypesOf: object from: aCompanionObject.
	^ self
		assignScope: object
		around: [ super visitCompanionObject: aCompanionObject ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitFile: aFile [
	| namespace |
	currentFile := self ensureFileFrom: aFile filename asFileReference.
	namespace := aFile name
			ifNotNil: [ :package | self ensureNamespaceFromNames: (package names collect: [ :each | each source ]) ].
	^ self assignScope: namespace around: [ super visitFile: aFile ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitFunctionDeclaration: aFunctionDeclaration [
	| function |
	function := (self currentScope notNil and: [ self currentScope isType ])
			ifTrue: [ self ensureMethodFrom: aFunctionDeclaration in: self currentScope ]
			ifFalse: [ self ensureFunctionFrom: aFunctionDeclaration in: self currentScope ].
	^ self
		assignScope: function
		around: [ super visitFunctionDeclaration: aFunctionDeclaration ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitFunctionValueParameter: aFunctionValueParameter [
	| parameter |
	parameter := self
			ensureParameterNamed: aFunctionValueParameter parameter name source
			typed: aFunctionValueParameter parameter type
			from: aFunctionValueParameter
			in: self currentScope.
	^ super visitFunctionValueParameter: aFunctionValueParameter
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitGetter: aGetter [
	| getter |
	getter := (self currentScope isNotNil and: [ self currentScope isType ])
			ifTrue: [ FAMIXMethod new
					name: aGetter parent declaration name source , '.get';
					parentType: self currentScope;
					sourceAnchor: (self sourceAnchorFrom: aGetter);
					mooseModel: model;
					yourself ]
			ifFalse: [ FAMIXFunction new
					name: aGetter parent declaration name source , '.get';
					container: self currentScope;
					sourceAnchor: (self sourceAnchorFrom: aGetter);
					mooseModel: model;
					yourself ].
	currentFile addEntity: getter.
	^ self assignScope: getter around: [ super visitGetter: aGetter ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitMultiVariableDeclaration: aMultiVariableDeclaration [
	(self currentScope notNil
		and: [ (self currentScope isFunction or: [ self currentScope isMethod ])
				and: [ aMultiVariableDeclaration parent isKindOf: KotlinPropertyDeclarationNode ] ])
		ifTrue: [ (aMultiVariableDeclaration variables
				reject: [ :each | each name source = '_' ])
				do: [ :each | 
					self
						ensureLocalVariableFrom: aMultiVariableDeclaration parent
						declaration: each
						in: self currentScope ] ].
	^ super visitMultiVariableDeclaration: aMultiVariableDeclaration
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitObjectDeclaration: anObjectDeclaration [
	| object |
	object := self
			createObjectFrom: anObjectDeclaration
			in: self currentScope.
	self recordSuperTypesOf: object from: anObjectDeclaration.
	^ self
		assignScope: object
		around: [ super visitObjectDeclaration: anObjectDeclaration ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitPostfixExpression: aPostfixExpression [
	((aPostfixExpression suffix isKindOf: KotlinCallSuffixNode)
		and: [ self currentScope notNil
				and: [ self currentScope isFunction or: [ self currentScope isMethod ] ] ])
		ifTrue: [ (self calleeOf: aPostfixExpression)
				ifNotNil: [ :callee | 
					self
						ensureInvocationFrom: aPostfixExpression
						callee: callee
						in: self currentScope ] ].
	^ super visitPostfixExpression: aPostfixExpression
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitPropertyDeclaration: aPropertyDeclaration [
	(self currentScope isNil or: [ self currentScope isNamespace ])
		ifTrue: [ self ensureGlobalVariableNamed: aPropertyDeclaration declaration name source typed: aPropertyDeclaration declaration type from: aPropertyDeclaration in: self currentScope ]
		ifFalse: [ (self currentScope isFunction or: [ self currentScope isMethod ])
				ifFalse: [ self ensurePropertyFrom: aPropertyDeclaration in: self currentScope ] ].
	^ super visitPropertyDeclaration: aPropertyDeclaration
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitSecondaryConstructor: aSecondaryConstructor [
	| constructor |
	constructor := self ensureSecondaryConstructorFrom: aSecondaryConstructor in: self currentScope.
	^ self
		assignScope: constructor
		around: [ super visitSecondaryConstructor: aSecondaryConstructor ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitSetter: aSetter [
	| setter |
	setter := (self currentScope isNotNil and: [ self currentScope isType ])
			ifTrue: [ FAMIXMethod new
					name: aSetter parent declaration name source , '.set';
					parentType: self currentScope;
					sourceAnchor: (self sourceAnchorFrom: aSetter);
					mooseModel: model;
					yourself ]
			ifFalse: [ FAMIXFunction new
					name: aSetter parent declaration name source , '.set';
					container: self currentScope;
					sourceAnchor: (self sourceAnchorFrom: aSetter);
					mooseModel: model;
					yourself ].
	currentFile addEntity: setter.
	^ self
		assignScope: setter
		around: [ aSetter parameter
				ifNotNil: [ :aParameter | 
					self
						ensureParameterNamed: aParameter parameter name source
						typed: aParameter parameter type
						from: aParameter
						in: setter ].
			super visitSetter: aSetter ]
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitSingleAnnotation: aSingleAnnotation [
	(aSingleAnnotation parent attributeNamed: #modelObject ifAbsent: [ nil ])
		ifNotNil: [ :entity | self ensureAnnotationInstanceFrom: aSingleAnnotation in: entity ].
	^ super visitSingleAnnotation: aSingleAnnotation
]

{ #category : 'visiting' }
GtSmaCCKotlinImporter >> visitVariableDeclaration: aVariableDeclaration [
	(self currentScope notNil
		and: [ (self currentScope isFunction or: [ self currentScope isMethod ])
				and: [ aVariableDeclaration parent isKindOf: KotlinPropertyDeclarationNode ] ])
		ifTrue: [ self
				ensureLocalVariableFrom: aVariableDeclaration parent
				declaration: aVariableDeclaration
				in: self currentScope ].
	^ super visitVariableDeclaration: aVariableDeclaration
]
