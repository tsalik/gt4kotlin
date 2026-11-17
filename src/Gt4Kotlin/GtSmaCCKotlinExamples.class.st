Class {
	#name : 'GtSmaCCKotlinExamples',
	#superclass : 'Object',
	#category : 'Gt4Kotlin-Examples-Kotlin',
	#package : 'Gt4Kotlin',
	#tag : 'Examples-Kotlin'
}

{ #category : 'examples' }
GtSmaCCKotlinExamples >> classExtendingClassAndImplementingInterface [
	<gtExample>
	<return: #FAMIXClass>
	| directory model child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

open class Base'.
					'A.kt' -> 'package com.example

interface A'.
					'Derived.kt'
						-> 'package com.example

class Derived : Base(), A'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 2.
	child := model allModelClasses detect: [ :each | each name = 'Derived' ].
	self
		assert: (child superInheritances collect: [ :each | each superclass name ]) asSet
		equals: #('A' 'Base') asSet.
	^ child
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> classExtendingDefaultImportType [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance builtInType child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'CustomException.kt' -> 'package com.example

class CustomException : Exception() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	builtInType := model allTypes detect: [ :each | each name = 'Exception' ].
	child := model allModelClasses detect: [ :each | each name = 'CustomException' ].
	self assert: inheritance superclass == builtInType.
	self assert: inheritance subclass == child.
	self assert: builtInType isStub.
	self assert: builtInType container mooseName equals: 'kotlin'.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> classImplementingDefaultImportTypeFromKotlinTextPackage [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance defaultImportType child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Buffer.kt' -> 'package com.example

abstract class Buffer : Appendable'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	defaultImportType := model allTypes
			detect: [ :each | each name = 'Appendable' ].
	child := model allModelClasses detect: [ :each | each name = 'Buffer' ].
	self assert: inheritance superclass == defaultImportType.
	self assert: inheritance subclass == child.
	self assert: defaultImportType isStub.
	self assert: defaultImportType container mooseName equals: 'kotlin::text'.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> classImplementingInterfaceByDelegation [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance interface child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

interface Base {}'.
					'Derived.kt'
						-> 'package com.example

class Derived(impl: Base) : Base by impl {}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	interface := model allClasses detect: [ :each | each name = 'Base' ].
	child := model allModelClasses detect: [ :each | each name = 'Derived' ].
	self assert: inheritance superclass == interface.
	self assert: inheritance subclass == child.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> classImplementingInterfaceInTheSamePackage [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance interface child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

interface Base {}'.
					'Derived.kt'
						-> 'package com.example

class Derived : Base {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	interface := model allClasses detect: [ :each | each name = 'Base' ].
	child := model allModelClasses detect: [ :each | each name = 'Derived' ].
	self assert: inheritance superclass == interface.
	self assert: inheritance subclass == child.
	self assert: interface isInterface.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> companionObjectContainer [
	<gtExample>
	<return: #FAMIXClass>
	| directory model outer companion |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example

class Outer {
        companion object {}
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses size equals: 2.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	companion := model allModelClasses detect: [ :each | each name = 'Companion' ].
	self assert: companion isKotlinObject.
	self assert: outer container mooseName equals: 'com::example'.
	self assert: companion container == outer.
	self assert: companion mooseName equals: 'com::example::Outer::Companion'.
	^ companion
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> companionObjectImplementingInterfaceInTheSamePackage [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance interface child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

interface Base {}'.
					'Outer.kt'
						-> 'package com.example

class Outer {
	companion object : Base {}
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	interface := model allClasses detect: [ :each | each name = 'Base' ].
	child := model allModelClasses detect: [ :each | each name = 'Companion' ].
	self assert: inheritance superclass == interface.
	self assert: inheritance subclass == child.
	self assert: interface isInterface.
	self assert: child isKotlinObject.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> companionObjectMethod [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model outer companion method |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example

class Outer {
	companion object {
		fun create() {}
	}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	companion := model allModelClasses detect: [ :each | each name = 'Companion' ].
	self assert: (model allModelMethods select: [ :each | each name = 'create' ]) size equals: 1.
	method := model allModelMethods detect: [ :each | each name = 'create' ].
	self assert: method parentType == companion.
	self assert: (companion methods includes: method).
	self assert: (outer methods includes: method) not.
	self assert: method mooseName equals: 'com::example::Outer::Companion.create()'.
	self assert: method sourceText equals: 'fun create() {}'.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> companionObjectPropertyGetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model outer companion getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example

class Outer {
    companion object {
        val greeting: String
            get() {
                return "Hello"
            }
    }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	companion := model allModelClasses detect: [ :each | each name = 'Companion' ].
	self assert: model allModelMethods size equals: 1.
	getters := model allModelMethods
			select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter parentType == companion.
	self assert: (companion methods includes: getter).
	self assert: (outer methods includes: getter) not.
	self assert: getter mooseName equals: 'com::example::Outer::Companion.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> customGenericDeclaredType [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model method responseClass |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Api.kt'
						-> 'package com.example

interface Api {
        fun items(): Response<List<Item>>
}
'.
					'Response.kt'
						-> 'package com.example

class Response<T>(val data: T)

class Item
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'items' ].
	responseClass := model allModelClasses
			detect: [ :each | each name = 'Response' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: method declaredType == responseClass.
	self assert: responseClass isStub not.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> declaredTypeInTheSamePackage [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute classB |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'A.kt'
						-> 'package com.example

class A {
	lateinit var b: B
}
'.
					'B.kt'
						-> 'package com.example

class B
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	attribute := model allAttributes detect: [ :each | each name = 'b' ].
	classB := model allModelClasses detect: [ :each | each name = 'B' ].
	self assert: attribute declaredType == classB.
	self assert: classB isStub not.
	self assert: classB container mooseName equals: 'com::example'.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> declaredTypesForwardReference [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute classA classB |
	directory := self
			sourceDirectoryWithFiles: {'a/A.kt' -> 'package a

import b.B

class A {
        lateinit var b: B
}
'.
					'b/B.kt' -> 'package b

class B
'} asDictionary.
	self
		assert: (KotlinParser sourceFilesIn: directory) first basename
		equals: 'A.kt'.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes first.
	classA := model allModelClasses detect: [ :each | each name = 'A' ].
	classB := model allModelClasses detect: [ :each | each name = 'B' ].
	self assert: attribute name equals: 'b'.
	self assert: attribute parentType == classA.
	self assert: attribute declaredType == classB.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> destructuringDeclarationsExplicitTypes [
	<gtExample>
	<return: #Collection>
	| directory model localVariables a b stringType intType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    fun greet(pair: Pair<String, Int>) {
        val (a: String, b: Int) = pair
    }

}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	localVariables := model allLocalVariables.
	self assert: localVariables size equals: 2.
	a := localVariables detect: [ :each | each name = 'a' ].
	b := localVariables detect: [ :each | each name = 'b' ].
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	intType := model allTypes detect: [ :each | each name = 'Int' ].
	self assert: a declaredType == stringType.
	self assert: b declaredType == intType.
	^ localVariables
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> destructuringDeclarationsLocalVariables [
	<gtExample>
	<return: #Collection>
	| directory model localVariables |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    fun greet(pair: Pair<String, String>) {
        val (a,b) = pair
    }

}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	localVariables := model allLocalVariables.
	self assert: localVariables size equals: 2.
	^ localVariables
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> destructuringDeclarationsUnderscoreIsNotALocalVariable [
	<gtExample>
	<return: #FMAIXLocalVariable>
	| directory model localVariables local |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    fun greet(pair: Pair<String, String>) {
        val (_,b) = pair
    }

}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	localVariables := model allLocalVariables.
	self assert: localVariables size equals: 1.
	local := model allLocalVariables first.
	self assert: local name equals: 'b'.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> excludedDirectoriesAreNotImported [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryWithFiles: {'app/src/main/kotlin/com/example/Example.kt'
						-> 'package com.example
class Example'.
					'app/build/generated/com/example/Generated.kt'
						-> 'package com.example
class Generated'.
					'core/data/src/main/kotlin/com/example/data/ModuleDependency.kt'
						-> 'package com.example.data
class ModuleDependency'.
					'core/data/build/generated/com/example/data/GeneratedModuleDependency.kt'
						-> 'package com.example.data
class GeneratedModuleDependency'.
					'build-logic/convention/src/main/kotlin/ConventionPlugin.kt'
						-> 'class ConventionPlugin'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			excluding: #('build' 'build-logic');
			buildKotlinModel.
	self
		assert: (model allModelClasses collect: #name) asArray sorted
		equals: #('Example' 'ModuleDependency').
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> genericMethodParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model method parameter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun <T> identity(value: T): T = value
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'identity' ].
	self assert: method parameters size equals: 1.
	parameter := method parameters first.
	self assert: parameter name equals: 'value'.
	self assert: parameter parentBehaviouralEntity == method.
	self assert: parameter sourceText equals: 'value: T'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInDifferentPackagesModel [
	<gtExample>
	<return: #MooseModel>
	| directory model inheritance parent child |
	directory := self
			sourceDirectoryWithFiles: {'com/vehicles/Vehicle.kt'
						-> '
						package com.vehicles
						
						open class Vehicle {}'.
					'com/cars/Car.kt'
						-> '
						package com.cars
						
						import com.vehicles.Vehicle
						class Car : Vehicle() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	parent := model allModelClasses detect: [ :each | each name = 'Vehicle' ].
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance subclass == child.
	self assert: inheritance superclass == parent.
	self assert: parent isStub not.
	self assert: parent container name equals: 'vehicles'.
	self assert: child container name equals: 'cars'.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInDifferentPackagesWithImportAlias [
	"Kotlin only: Java has no import aliases, so there is no Java example to compare with"

	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance parent child |
	directory := self
			sourceDirectoryWithFiles: {'com/vehicles/Vehicle.kt'
						-> '
	package com.vehicles
	
	open class Vehicle
	'.
					'com/cars/Car.kt'
						-> '
	package com.cars
	
	import com.vehicles.Vehicle as Transport
	
	class Car : Transport()
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	parent := model allModelClasses detect: [ :each | each name = 'Vehicle' ].
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance subclass == child.
	self assert: inheritance superclass == parent.
	self assert: parent isStub not.
	self assert: parent container name equals: 'vehicles'.
	self assert: (model allTypes noneSatisfy: [:each | each name = 'Transport']). 
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInDifferentPackagesWithStarImport [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance parent child |
	directory := self
			sourceDirectoryWithFiles: {'com/vehicles/Vehicle.kt'
						-> '
						package com.vehicles
						
						class Vehicle {}'.
					'com/cars/Car.kt'
						-> '
						package com.cars
						
						import com.vehicles.*
						class Car : Vehicle() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	parent := model allModelClasses detect: [ :each | each name = 'Vehicle' ].
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance subclass == child.
	self assert: inheritance superclass == parent.
	self assert: parent isStub not.
	self assert: parent container name equals: 'vehicles'.
	self assert: child container name equals: 'cars'.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInTheSamePackage [
	<gtExample>
	<return: #FAMIXInheritance>
	| model inheritance parent child |
	model := self inheritanceBetweenClassesInTheSamePackageModel.
	inheritance := model allInheritanceDefinitions first.
	parent := model allModelClasses detect: [ :each | each name = 'Vehicle' ].
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance superclass == parent.
	self assert: inheritance subclass == child.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInTheSamePackageModel [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Vehicle.kt'
						-> '
			package com.example
			
			open class Vehicle {}
			'.
					'Car.kt'
						-> '
			package com.example
			
			class Car : Vehicle() {}
			'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInTheSamePackageOnTypes [
	<gtExample>
	<return: #FAMIXClass>
	| model inheritance parent child |
	model := self inheritanceBetweenClassesInTheSamePackageModel.
	inheritance := model allInheritanceDefinitions first.
	parent := model allModelClasses detect: [ :each | each name = 'Vehicle' ].
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: child superInheritances size equals: 1.
	self assert: (child superInheritances includes: inheritance).
	self assert: parent subInheritances size equals: 1.
	self assert: (parent subInheritances includes: inheritance).
	^ child
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceBetweenClassesInTheSamePackageSourceAnchor [
      <gtExample>
      <return: #FAMIXInheritance>
      | model inheritance |
      model := self inheritanceBetweenClassesInTheSamePackageModel.
      inheritance := model allInheritanceDefinitions first.
      self assert: inheritance sourceText equals: 'Vehicle'.
      ^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceFromClassOutsideTheModel [
      <gtExample>
      <return: #MooseModel>
      | directory model inheritance child |
      directory := self
                      sourceDirectoryNamed: 'com/package'
                      withFiles: {'Car.kt'
                                              -> '
                      package com.example

                      class Car : Vehicle() {}
                      '} asDictionary.
      model := GtSmaCCKotlinImporter new
                      baseDirectory: directory;
                      buildKotlinModel.
      self assert: model allInheritanceDefinitions size equals: 1.
      inheritance := model allInheritanceDefinitions first.
      child := model allModelClasses detect: [:each | each name = 'Car'].
      self assert: inheritance subclass == child.
      self assert: inheritance superclass name equals: 'Vehicle'.
      self assert: inheritance superclass isStub.
      self assert: inheritance superclass container name equals: '__UNKNOWN__'.
      ^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceFromImportedClassOutsideTheModel [
	<gtExample>
	<return: #MooseModel>
	| directory model inheritance child |
	directory := self
			sourceDirectoryWithFiles: {'com/cars/Car.kt'
						-> '
						package com.cars
						
						import org.vehicles.Vehicle
					  class Car : Vehicle() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance subclass == child.
	self assert: inheritance superclass name equals: 'Vehicle'.
	self assert: inheritance superclass isStub.
	self assert: inheritance superclass container name equals: 'vehicles'.
	self assert: inheritance superclass container parentScope name equals: 'org'.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> inheritanceFromSamePackageClassWhenImportAliasHidesOriginalName [
	"Kotlin only: Java has no import aliases, so there is no Java example to compare with"

	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance child |
	directory := self
			sourceDirectoryWithFiles: {'com/vehicles/Vehicle.kt'
						-> '
        package com.vehicles

        open class Vehicle
        '.
					'com/cars/Vehicle.kt'
						-> '
        package com.cars

        open class Vehicle
        '.
					'com/cars/Car.kt'
						-> '
        package com.cars

        import com.vehicles.Vehicle as Transport

        class Car : Vehicle()
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	child := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: inheritance subclass == child.
	self assert: inheritance superclass isStub not.
	self assert: inheritance superclass container name equals: 'cars'.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> interfaceExtendingInterface [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance parent child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

interface Base {}'.
					'Derived.kt' -> 'package com.example

interface Derived : Base {}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	parent := model allClasses detect: [ :each | each name = 'Base' ].
	child := model allClasses detect: [ :each | each name = 'Derived' ].
	self assert: inheritance superclass == parent.
	self assert: inheritance subclass == child.
	self assert: parent isInterface.
	self assert: child isInterface.
	self assert: model allModelClasses isEmpty.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> localVariableIsNotAnAttribute [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
	private lateinit var name: String

	fun greet(): String {
		val greeting: String = "Hello"
		return greeting
	}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes first.
	class := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: attribute name equals: 'name'.
	self assert: attribute parentType == class.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> namedCompanionObjectContainer [
	<gtExample>
	<return: #FAMIXClass>
	| directory model outer companion |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example

class Outer {
        companion object Factory {}
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses size equals: 2.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	companion := model allModelClasses detect: [ :each | each name = 'Factory' ].
	self assert: companion isKotlinObject.
	self assert: outer container mooseName equals: 'com::example'.
	self assert: companion container == outer.
	self assert: companion mooseName equals: 'com::example::Outer::Factory'.
	^ companion
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> nestedClassContainer [
	<gtExample>
	<return: #FAMIXClass>
	| directory model outer inner |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example;

class Outer {
	class Inner {}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses size equals: 2.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	inner := model allModelClasses detect: [ :each | each name = 'Inner' ].
	self assert: outer container mooseName equals: 'com::example'.
	self assert: inner container == outer.
	self assert: inner mooseName equals: 'com::example::Outer::Inner'.
	^ inner
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> nestedObjectContainer [
	<gtExample>
	<return: #FAMIXClass>
	| directory model outer inner |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Outer.kt'
						-> 'package com.example

class Outer {
	object Inner {}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses size equals: 2.
	outer := model allModelClasses detect: [ :each | each name = 'Outer' ].
	inner := model allModelClasses detect: [ :each | each name = 'Inner' ].
	self assert: inner isKotlinObject.
	self assert: outer container mooseName equals: 'com::example'.
	self assert: inner container == outer.
	self assert: inner mooseName equals: 'com::example::Outer::Inner'.
	self assert: inner isKotlinObject.
	^ inner
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> objectAsDeclaredType [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute classA objectB |
	directory := self
			sourceDirectoryWithFiles: {'a/A.kt' -> 'package a

import b.B

class A {
        val b: B = B
}
'.
					'b/B.kt' -> 'package b

object B
'} asDictionary.
	self
		assert: (KotlinParser sourceFilesIn: directory) first basename
		equals: 'A.kt'.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes first.
	classA := model allModelClasses detect: [ :each | each name = 'A' ].
	objectB := model allModelClasses detect: [ :each | each name = 'B' ].
	self assert: objectB isKotlinObject.
	self assert: attribute name equals: 'b'.
	self assert: attribute parentType == classA.
	self assert: attribute declaredType == objectB.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> objectExpressionIsParsedAsTrailingLambda [
	"The SmaCC Kotlin grammar is ambiguous here: objectLiteral has an optional class body, so the parser reads `object : Greeter` as a bodyless object literal and its `{ ... }` as a trailing lambda passed to it. The object literal is visited, but its members are not inside it."
	<gtExample>
	<return: #KotlinObjectLiteralNode>
	| ast objectLiteral greet |
	ast := KotlinParser
			parse: 'package com.example

interface Greeter {
    fun greet()
}

fun greeter(): Greeter = object : Greeter {
    override fun greet() {}
}'.
	objectLiteral := (ast allNodesOfType: KotlinObjectLiteralNode) first.
	self assert: objectLiteral source asString equals: 'object : Greeter'.
	self assert: objectLiteral declarations isEmpty.
	self assert: objectLiteral parent suffix class equals: KotlinCallSuffixNode.
	greet := (ast allNodesOfType: KotlinFunctionDeclarationNode)
			detect: [ :each | 
				each name source = 'greet'
					and: [ each source includesSubstring: 'override' ] ].
	self assert: (greet allParents includes: objectLiteral) not.
	self
		assert: (greet allParents anySatisfy: [ :each | each isKindOf: KotlinLambdaExpressionNode ]).
	^ objectLiteral
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> objectImplementingInterfaceInTheSamePackage [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance interface child |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Base.kt' -> 'package com.example

interface Base {}'.
					'Derived.kt'
						-> 'package com.example

object Derived : Base {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	interface := model allClasses detect: [ :each | each name = 'Base' ].
	child := model allModelClasses detect: [ :each | each name = 'Derived' ].
	self assert: inheritance superclass == interface.
	self assert: inheritance subclass == child.
	self assert: interface isInterface.
	self assert: child isKotlinObject.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> returnParenthesizedExpressionIsNotAnInvocation [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        fun length(size: Int): Int {
                return (size - 1)
        }
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations isEmpty.
	^ model
]

{ #category : 'examples - invocations' }
GtSmaCCKotlinExamples >> returnParenthesizedExpressionWithNavigationCallIsAnInvocation [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        fun duration(base: Long, percentage: Float): Long {
                return (base * percentage).toLong()
        }
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations size equals: 1.
	invocation := model allInvocations first.
	self assert: invocation signature equals: 'toLong'.
	self assert: invocation receiverSourceCode equals: '(base * percentage)'.
	self assert: invocation sourceText equals: '(base * percentage).toLong()'.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> sincleClassModelSourceLanguage [
	<gtExample>
	<return: #MooseModel>
	| model file |
	model := self singleClassModel.
	file := model allFiles first.
	self assert: model sourceLanguage class equals: FAMIXKotlinSourceLanguage.
	self assert: file sourceLanguage equals:  model sourceLanguage.
	^ model.
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttribute [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute class stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
	private lateinit var name: String
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes first.
	class := model allModelClasses detect: [ :each | each name = 'Car' ].
	self assert: attribute name equals: 'name'.
	self assert: attribute parentType == class.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: attribute declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttributeGenericType [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                private val names: List<String> = emptyList()
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	attribute := model allAttributes detect: [ :each | each name = 'names' ].
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: attribute declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttributeInFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model attribute file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
        private lateinit var name: String
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	file := model allFiles detect: [ :each | each name = 'Car.kt' ].
	attribute := model allAttributes first.
	self assert: file entities size equals: 2.
	self assert: (file entities includes: attribute).
	^ file
]

{ #category : 'examples-type-inference' }
GtSmaCCKotlinExamples >> singleClassAttributeInferredType [
	<gtExample>
	<noTest>
	<return: #FAMIXAttribute>
	| directory model attribute stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
	private val greet = "Hello"
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes detect: [ :each | each name = 'greet' ].
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: attribute declaredType == stringType.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttributeModifiers [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
        private lateinit var name: String
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	attribute := model allAttributes first.
	self assert: attribute isPrivate.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttributeSourceAnchor [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
	private lateinit var name: String
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	attribute := model allAttributes first.
	self assert: attribute sourceText equals: 'private lateinit var name: String'.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassAttributeTypeInferenceNilDeclaredType [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
	private val greet = "Hello"
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes detect: [:each | each name = 'greet'].
	self assert: attribute declaredType isNil.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassConstructorLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model constructor local class stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        private val name: String = "Example"

        constructor() {
                val greeting: String = "Hello"
        }
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	self assert: model allAttributes first name equals: 'name'.
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	constructor := model allModelMethods detect: [ :each | each isConstructor ].
	self assert: constructor parentType == class.
	self assert: local name equals: 'greeting'.
	self assert: local parentBehaviouralEntity == constructor.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassConstructorParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model constructor parameter stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example(message: String)
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	constructor := model allModelMethods detect: [ :each | each isConstructor ].
	self assert: constructor parameters size equals: 1.
	parameter := constructor parameters first.
	self assert: parameter name equals: 'message'.
	self assert: parameter parentBehaviouralEntity == constructor.
	self assert: parameter sourceText equals: 'message: String'.
	self assert: ((model allWithType: FAMIXParameter) includes: parameter).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: parameter declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	self assert: constructor signature equals: 'Example(String)'.
	self assert: constructor mooseName equals: 'com::example::Example.Example(String)'.
	self assert: model allAttributes size equals: 0.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassConstructorParameterInFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model constructor parameter file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example(message: String)
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	constructor := model allModelMethods detect: [ :each | each isConstructor ].
	self assert: constructor parameters size equals: 1.
	parameter := constructor parameters first.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: parameter).
	^ file
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassConstructorParameterWithAttribute [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model class constructor message title stringType file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
package com.example

class Example(private val message: String, var title: String)'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: model allAttributes size equals: 2.
	self
		assert: (model allAttributes collect: [ :each | each name ]) asSet
		equals: #('message' 'title') asSet.
	self assert: (model allAttributes allSatisfy: [ :each | each parentType == class ]).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: (model allAttributes allSatisfy: [ :each | each declaredType == stringType ]).
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	message := model allAttributes detect: [ :each | each name = 'message' ].
	title := model allAttributes detect: [ :each | each name = 'title' ].
	self assert: message isFinal.
	self assert: title isFinal not.
	self assert: message isPrivate.
	self assert: title isPrivate not.
	self assert: message sourceText equals: 'private val message: String'.
	self assert: title sourceText equals: 'var title: String'.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: message).
	self assert: (file entities includes: title).
	constructor := model allModelMethods detect: [ :each | each isConstructor ].
	self assert: constructor parameters size equals: 2.
	self
		assert: (constructor parameters collect: [ :each | each name ]) asSet
		equals: #('message' 'title') asSet.
	self
		assert: (constructor parameters allSatisfy: [ :each | each parentBehaviouralEntity == constructor ]).
	^ message
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassConstructorWithTwoParameters [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model constructor class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example
class Example(first: String, second: String)'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	constructor := model allModelMethods first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: constructor name equals: 'Example'.
	self assert: constructor isConstructor.
	self assert: constructor parentType == class.
	self assert: constructor signature equals: 'Example(String, String)'.
	self assert: constructor parameters size equals: 2.
	self
		assert: (constructor parameters collect: [ :each | each name ]) asSet
		equals: #('first' 'second') asSet.
	self assert: constructor sourceText equals: '(first: String, second: String)'.
	^ constructor
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFile [
	<gtExample>
	<return: #FAMIXFileGroup>
	| directory model file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'class Example'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFiles size equals: 1.
	file := model allFiles at: 1.
	self assert: file name equals: 'Example.kt'.
	^ model allFiles
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model file class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	class Example
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFiles size equals: 1.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: class isKotlinObject not.
	self assert: file entities size equals: 1.
	self assert: file entities first == class.
	self assert: (class containerFiles includes: file).
	^ file.
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFileSource [
	<gtExample>
	<return: #FAMIXFile>
	| file |
	file := self singleClassFile first.
	self assert: file mooseName equals: './com/example/Example.kt'.
	self assert: file sourceText equals: 'class Example'.
	^ file
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFileStyler [
	<gtExample>
	<return: #FAMIXFile>
	| file |
	file := self singleClassFileSource.
	self assert: file gtStyler notNil.
	^ file
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFinalAttribute [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Car.kt'
						-> 'package com.example

class Car {
        private val name: String = ""
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	attribute := model allAttributes first.
	self assert: attribute isFinal.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassFolders [
	<gtExample>
	<return: #FAMIXFolder>
	| model root example |
	model := self singleClassModel.
	self
		assert: (model allFolders collect: #mooseName) asArray sorted
		equals: #('.' './com' './com/example').
	root := model allFolders detect: [ :each | each belongsTo isNil ].
	self assert: root name equals: '.'.
	example := model allFolders detect: [ :each | each name = 'example' ].
	self assert: (example files collect: #name) asArray equals: #('Example.kt').
	^ root
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassImplicitEmptyConstructor [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example()
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 0.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassInitializer [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model initializer class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    init {
        // empty block
    }
    
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	initializer := model allModelMethods first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: initializer name equals: '$Example'.
	self assert: initializer parentType == class.
	self assert: initializer signature equals: '$Example()'.
	^ initializer
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassInitializerLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model initializer local class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    private lateinit var name: String

    init {
        val greeting: String = "Hello"
        name = greeting
    }
    
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allAttributes size equals: 1.
	self assert: model allAttributes first name equals: 'name'.
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	initializer := model allModelMethods detect: [ :each | each name = '$Example' ].
	self assert: initializer parentType == class.
	self assert: local name equals: 'greeting'.
	self assert: local parentBehaviouralEntity == initializer.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassLocalVariableTypeInferenceNilDeclaredType [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model localVariable |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
	
	fun greet() {
		val greet = "Hello" 
	}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allLocalVariables size equals: 1.
	localVariable := model allLocalVariables detect: [:each | each name = 'greet'].
	self assert: localVariable declaredType isNil.
	^ localVariable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethod [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model class method |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example {
		fun greet() {}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: model allModelMethods size equals: 1.
	method := model allModelMethods detect: [:each | each name = 'greet'].
	self assert: method parentType == class.
	self assert: (class methods includes: method).
	self assert: method mooseName equals: 'com::example::Example.greet()'.
	self assert: method sourceText equals: 'fun greet() {}'.
	^ method.
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodFunctionTypeParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model method parameter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun onClick(handler: (Int) -> Unit) {}
        }
        '} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'onClick' ].
	parameter := method parameters first.
	self assert: parameter name equals: 'handler'.
	self assert: parameter declaredType name equals: '(Int) -> Unit'.
	self assert: parameter declaredType isStub.
	self assert: parameter declaredType container name equals: '__UNKNOWN__'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodGenericParameterType [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model method parameter listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun greet(names: List<String>) {}
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	parameter := method parameters first.
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: parameter declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodGenericReturnType [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model method listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun names(): List<String> {
                        return emptyList()
                }
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'names' ].
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: method declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodImplicitUnitReturnType [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model method unitType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun greet() {}
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	unitType := model allTypes detect: [ :each | each name = 'Unit' ].
	self assert: method declaredType == unitType.
	self assert: unitType isStub.
	self assert: unitType container mooseName equals: 'kotlin'.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model class method file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example {
		fun greet() {}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFiles size equals: 1.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: file entities size equals: 2.
	class := model allModelClasses detect: [:each | each name = 'Example'].
	method := class methods detect: [:each | each name = 'greet'].
	self assert: (file entities includes: method).
	^ file
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInvocation [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation caller callee |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        fun greet(): String {
                return greeting()
        }

        private fun greeting(): String {
                return "Hello";
        }
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations size equals: 1.
	invocation := model allInvocations first.
	caller := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: invocation sender == caller.
	self assert: invocation signature equals: 'greeting'.
	self assert: invocation sourceText equals: 'greeting()'.
	callee := model allModelMethods detect: [ :each | each name = 'greeting' ].
	self assert: invocation candidates size equals: 1.
	self assert: invocation candidates first == callee.
	self assert: invocation to first == callee.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInvocationExpressionWithReceiver [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation caller |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        private lateinit var greeter: Greeter

        fun greet(): String = greeter.greeting()
       
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations size equals: 1.
	invocation := model allInvocations first.
	caller := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: invocation sender == caller.
	self assert: invocation signature equals: 'greeting'.
	self assert: invocation receiverSourceCode equals: 'greeter'.
	self assert: invocation isAPotentialInvocation equals: true.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInvocationWithChainedReceiver [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation caller |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        private lateinit var greeter: Greeter

        fun greet(): String {
                return greeter.formatter.greeting()
        }
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations size equals: 1.
	invocation := model allInvocations first.
	caller := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: invocation sender == caller.
	self assert: invocation signature equals: 'greeting'.
	self assert: invocation receiverSourceCode equals: 'greeter.formatter'.
	self assert: invocation sourceText equals: 'greeter.formatter.greeting()'.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInvocationWithReceiver [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation caller callee |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        private lateinit var greeter: Greeter

        fun greet(): String {
                return greeter.greeting()
        }
}
'.
					'Greeter.kt'
						-> 'package com.example

class Greeter {
        fun greeting(): String {
                return "Hello"
        }
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInvocations size equals: 1.
	invocation := model allInvocations first.
	caller := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: invocation sender == caller.
	self assert: invocation signature equals: 'greeting'.
	self assert: invocation receiverSourceCode equals: 'greeter'.
	callee := model allModelMethods
			detect: [ :each | each name = 'greeting' and: [ each parentType name = 'Greeter' ] ].
	self assert: invocation candidates size equals: 1.
	self assert: invocation candidates first == callee.
	self assert: invocation to first == callee.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodInvocationWithUntypedAttributeReceiverMatchesByName [
	<gtExample>
	<return: #FAMIXInvocation>
	| directory model invocation greeterGreeting farewellGreeting |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
        private val greeter = makeGreeter()

        fun greet(): String {
                return greeter.greeting()
        }
}
'.
					'Greeter.kt'
						-> 'package com.example

class Greeter {
        fun greeting(): String {
                return "Hello"
        }
}

class Farewell {
        fun greeting(): String {
                return "Bye"
        }
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	greeterGreeting := model allModelMethods
			detect: [ :each | each name = 'greeting' and: [ each parentType name = 'Greeter' ] ].
	farewellGreeting := model allModelMethods
			detect: [ :each | each name = 'greeting' and: [ each parentType name = 'Farewell' ] ].
	invocation := model allInvocations
			detect: [ :each | each signature = 'greeting' ].
	self assert: invocation receiverSourceCode equals: 'greeter'.
	self
		assert: invocation candidates asSet
		equals: {greeterGreeting.
				farewellGreeting} asSet.
	^ invocation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model method local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
	fun greet(): String {
		val greeting: String = "Hello"
		return greeting
	}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: local name equals: 'greeting'.
	self assert: local parentBehaviouralEntity == method.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodLocalVariableGenericType [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model local listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun greet() {
                        val names: List<String> = emptyList()
                }
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	local := model allLocalVariables detect: [ :each | each name = 'names' ].
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: local declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ local
]

{ #category : 'examples-type-inference' }
GtSmaCCKotlinExamples >> singleClassMethodLocalVariableInferredType [
	<gtExample>
	<noTest>
	<return: #FAMIXLocalVariable>
	| directory model local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
	fun greet(): String {
		val greeting = "Hello"
		return greeting
	}
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables detect: [ :each | each name = 'greeting' ].
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodNullableParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model method parameter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                fun greet(message: String?) {}
        }
        '} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	parameter := method parameters first.
	self assert: parameter name equals: 'message'.
	self assert: parameter declaredType name equals: 'String?'.
	self assert: parameter declaredType isStub.
	self assert: parameter declaredType container name equals: '__UNKNOWN__'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model method parameter stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example {
		fun greet(message: String) {}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: method parameters size equals: 1.
	parameter := method parameters first.
	self assert: parameter name equals: 'message'.
	self assert: parameter parentBehaviouralEntity == method.
	self assert: parameter sourceText equals: 'message: String'.
	self assert: ((model allWithType: FAMIXParameter) includes: parameter).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: parameter declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	self assert: method signature equals: 'greet(String)'.
	self assert: method mooseName equals: 'com::example::Example.greet(String)'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodParameterInFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model method parameter file |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example {
		fun greet(message: String) {}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	self assert: method parameters size equals: 1.
	parameter := method parameters first.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: parameter).
	^ file
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassMethodReturnType [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model method stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	class Example {
		fun greet(): String {
			return "Hello"
		}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: method declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassModel [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'class Example'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: (model allModelClasses collect: #mooseName) asArray sorted equals: #('Example').
	self assert: (model allModelMethods size) equals: 0.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassNamespace [
	<gtExample>
	<return: #FAMIXNamespace>
	| directory model namespace class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
			package com.example

 		 class Example
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self
		assert: ((model allNamespaces collect: #mooseName) includes: 'com::example').
	namespace := model allNamespaces
			detect: [ :each | each mooseName = 'com::example' ].
	self assert: namespace name equals: 'example'.
	self assert: namespace parentScope name equals: 'com'.
	self assert: namespace parentScope parentScope isNil.
	class := model allModelClasses
			detect: [ :each | each mooseName = 'com::example::Example' ].
	self assert: class container equals: namespace.
	^ namespace
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPrimaryConstructorWithKeywordAndParameter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model constructor class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example
class Example constructor(message: String)'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	constructor := model allModelMethods first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: constructor name equals: 'Example'.
	self assert: constructor isConstructor.
	self assert: constructor parentType == class.
	self assert: constructor signature equals: 'Example(String)'.
	self assert: constructor sourceText equals: 'constructor(message: String)'.
	^ constructor
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPrimaryConstructorWithParameter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model constructor class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example
class Example(private val message: String)'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	constructor := model allModelMethods first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: constructor name equals: 'Example'.
	self assert: constructor isConstructor.
	self assert: constructor parentType == class.
	self assert: constructor name equals: 'Example'.
	self
		assert: constructor mooseName
		equals: 'com::example::Example.Example(String)'.
	self assert: constructor signature equals: 'Example(String)'.
	self assert: constructor parameters size equals: 1.
	self assert: constructor parameters first name equals: 'message'.
	self assert: constructor sourceText equals: '(private val message: String)'.
	^ constructor
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPrimaryEmptyConstructorNoKeyword [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example()
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 0.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPrimaryEmptyConstructorWithKeyword [
	<gtExample>
	<return: #MooseModel>
	| directory model |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example constructor()
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 0.
	^ model
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyExpressionGetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model class getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    val greeting: String
        get() = "Hello"
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	getters := model allModelMethods
			select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter parentType == class.
	self assert: getter mooseName equals: 'com::example::Example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyGetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model class getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    val greeting: String
        get() {
            return "Hello"
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	getters := model allModelMethods
			select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter parentType == class.
	self assert: getter mooseName equals: 'com::example::Example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyGetterAndSetter [
	<gtExample>
	<return: #Collection>
	| directory model class getter setter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    var greeting: String = "Hello"
        get() {
            return field
        }
        set(value) {
            field = value
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: model allModelMethods size equals: 2.
	getter := model allModelMethods detect: [ :each | each name = 'greeting.get' ].
	setter := model allModelMethods detect: [ :each | each name = 'greeting.set' ].
	self assert: getter ~~ setter.
	self assert: getter parentType == class.
	self assert: setter parentType == class.
	self assert: getter parameters isEmpty.
	self assert: setter parameters size equals: 1.
	^ {getter. setter}
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyGetterDestructuringDeclaration [
	<gtExample>
	<return: #Collection>
	| directory model getter localVariables |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    val greeting: String
        get() {
            val (a, b) = Pair("Hello", "World")
            return a + b
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	getter := model allModelMethods detect: [ :each | each name = 'greeting.get' ].
	self
		assert: (model allAttributes
				noneSatisfy: [ :each | #('a' 'b') includes: each name ]).
	localVariables := model allLocalVariables.
	self
		assert: (localVariables collect: [ :each | each name ]) asSet
		equals: #('a' 'b') asSet.
	self
		assert: (localVariables allSatisfy: [ :each | each parentBehaviouralEntity == getter ]).
	^ localVariables
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyGetterLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model getter local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    val greeting: String
        get() {
            val prefix: String = "Hello"
            return prefix
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: (model allAttributes noneSatisfy: [ :each | each name = 'prefix' ]).
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	getter := model allModelMethods detect: [ :each | each name = 'greeting.get' ].
	self assert: local name equals: 'prefix'.
	self assert: local parentBehaviouralEntity == getter.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertyPrivateSetterWithoutBody [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model class setters setter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    var count: Int = 0
        private set
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	setters := model allModelMethods select: [ :each | each name = 'count.set' ].
	self assert: setters size equals: 1.
	setter := setters first.
	self assert: setter parentType == class.
	self assert: setter parameters isEmpty.
	^ setter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertySetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model class setters setter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    var greeting: String = "Hello"
        set(value) {
            field = value
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	setters := model allModelMethods
			select: [ :each | each name = 'greeting.set' ].
	self assert: setters size equals: 1.
	setter := setters first.
	self assert: setter parentType == class.
	self assert: (class methods includes: setter).
	^ setter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassPropertySetterLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model setter local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {
    var greeting: String = "Hello"
        set(value) {
            val trimmed: String = value.trim()
            field = trimmed
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: (model allAttributes noneSatisfy: [ :each | each name = 'trimmed' ]).
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	setter := model allModelMethods detect: [ :each | each name = 'greeting.set' ].
	self assert: local name equals: 'trimmed'.
	self assert: local parentBehaviouralEntity == setter.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassSecondaryConstructor [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model constructor class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example
                          
  class Example {         
      constructor() {}                            
  }                       
  '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	constructor := model allModelMethods first.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: constructor name equals: 'Example'.
	self assert: constructor isConstructor.
	self assert: constructor parentType == class.
	self assert: constructor signature equals: 'Example()'.
	self assert: constructor sourceText equals: 'constructor() {}'.
	^ constructor
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassSecondaryConstructorParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model constructor parameter stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        class Example {
                constructor(message: String) {}
        }
        '}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	constructor := model allModelMethods detect: [ :each | each isConstructor ].
	self assert: constructor parameters size equals: 1.
	parameter := constructor parameters first.
	self assert: parameter name equals: 'message'.
	self assert: parameter parentBehaviouralEntity == constructor.
	self assert: parameter sourceText equals: 'message: String'.
	self assert: ((model allWithType: FAMIXParameter) includes: parameter).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: parameter declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	self assert: constructor signature equals: 'Example(String)'.
	self
		assert: constructor mooseName
		equals: 'com::example::Example.Example(String)'.
	self assert: model allAttributes size equals: 0.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassSourceAnchor [
	<gtExample>
	<return: #FAMIXClass>
	| model class directory |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'class Example'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: class sourceText equals: 'class Example'.
	^ class
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassTwoConstructors [
	<gtExample>
	<return: #Collection>
	| directory model constructors withParameter withoutParameter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example(message: String) {
        constructor() : this("Hello")
}
'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	constructors := model allModelMethods select: [ :each | each isConstructor ].
	self assert: constructors size equals: 2.
	withParameter := constructors
			detect: [ :each | each signature = 'Example(String)' ].
	withoutParameter := constructors
			detect: [ :each | each signature = 'Example()' ].
	self assert: withParameter parameters size equals: 1.
	self assert: withParameter parameters first name equals: 'message'.
	self assert: withoutParameter parameters isEmpty.
	self assert: (model allWithType: FAMIXParameter) size equals: 1.
	self assert: model allAttributes size equals: 0.
	^ constructors
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleClassTwoInitializers [
	<gtExample>
	<return: #FAMIXMethodGroup>
	| directory model initializers class |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

class Example {

    init {
        // first block
    }

    init {
        // second block
    }
    
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	initializers := model allModelMethods asArray.
	self assert: initializers size equals: 2.
	self assert: initializers first ~~ initializers second.
	class := model allModelClasses detect: [ :each | each name = 'Example' ].
	initializers
		do: [ :each | 
			self assert: each name equals: '$Example'.
			self assert: each parentType == class.
			self assert: each signature equals: '$Example()' ].
	^ model allModelMethods
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterface [
	<gtExample>
	<return: #FAMIXClass>
	| directory model interface |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Example.kt' -> 'package com.example

interface Example {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allClasses size equals: 1.
	interface := model allClasses first.
	self assert: interface name equals: 'Example'.
	self assert: interface isInterface.
	self assert: interface isStub not.
	^ interface
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodAnnotation [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model method annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

interface Example {
    @Deprecated fun greet()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == method.
	self assert: (method annotationInstances includes: annotation).
	self assert: annotation sourceText equals: '@Deprecated'.
	annotationType := annotation annotationType.
	self assert: annotationType class equals: FAMIXAnnotationType.
	self assert: annotationType name equals: 'Deprecated'.
	self assert: annotationType isStub.
	self assert: annotationType container mooseName equals: 'kotlin'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodAnnotationWithArguments [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model method annotations annotation ast |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

interface Example {
    @Deprecated("Use hello") fun greet()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == method.
	self assert: annotation sourceText equals: '@Deprecated("Use hello")'.
	self assert: annotation annotationType name equals: 'Deprecated'.
	self assert: annotation annotationType container mooseName equals: 'kotlin'.
	ast := annotation propertyNamed: #ast ifAbsent: [ nil ].
	self assert: (ast isKindOf: KotlinSingleAnnotationNode).
	self assert: ast source equals: '@Deprecated("Use hello")'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodAnnotationWithTwoStarImportsIsUnknown [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.*
import okhttp3.*

interface Example {
    @GET("topics") fun getTopics()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	annotationType := annotation annotationType.
	self assert: annotationType class equals: FAMIXAnnotationType.
	self assert: annotationType name equals: 'GET'.
	self assert: annotationType isStub.
	self assert: annotationType container mooseName equals: '__UNKNOWN__'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodDefaultAnnotationWithStarImport [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.*

interface Example {
    @Deprecated("Use hello") fun greet()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	annotationType := annotation annotationType.
	self assert: annotationType name equals: 'Deprecated'.
	self assert: annotationType container mooseName equals: 'kotlin'.
	self
		assert: ((model allWithType: FAMIXAnnotationType)
				noneSatisfy: [ :each | each container mooseName = 'retrofit2::http' ]).
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodImportedAnnotationOutsideTheModel [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model method annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.GET

interface Example {
    @GET("topics") fun getTopics()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'getTopics' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == method.
	self assert: annotation sourceText equals: '@GET("topics")'.
	annotationType := annotation annotationType.
	self assert: annotationType class equals: FAMIXAnnotationType.
	self assert: annotationType name equals: 'GET'.
	self assert: annotationType isStub.
	self assert: annotationType container mooseName equals: 'retrofit2::http'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodImportedAnnotationWithAlias [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model method annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.GET as Get

interface Example {
    @Get("topics") fun getTopics()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'getTopics' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == method.
	self assert: annotation sourceText equals: '@Get("topics")'.
	annotationType := annotation annotationType.
	self assert: annotationType class equals: FAMIXAnnotationType.
	self assert: annotationType name equals: 'GET'.
	self assert: annotationType isStub.
	self assert: annotationType container mooseName equals: 'retrofit2::http'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodParameterAnnotation [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model parameter annotations annotation |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.Query

interface Example {
    fun getTopics(@Query("id") ids: String)
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	parameter := (model allWithType: FAMIXParameter) detect: [ :each | each name = 'ids' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == parameter.
	self assert: (parameter annotationInstances includes: annotation).
	self assert: annotation sourceText equals: '@Query("id")'.
	self assert: annotation annotationType name equals: 'Query'.
	self assert: annotation annotationType container mooseName equals: 'retrofit2::http'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodStarImportedAnnotationOutsideTheModel [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model method annotations annotation annotationType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

import retrofit2.http.*

interface Example {
    @GET("topics") fun getTopics()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'getTopics' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == method.
	annotationType := annotation annotationType.
	self assert: annotationType class equals: FAMIXAnnotationType.
	self assert: annotationType name equals: 'GET'.
	self assert: annotationType isStub.
	self assert: annotationType container mooseName equals: 'retrofit2::http'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfaceMethodTwoAnnotations [
	<gtExample>
	<return: #FMAIXAnnotationInstanceGroup>
	| directory model method annotations deprecated suppress |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

interface Example {
    @Deprecated("x") @Suppress("y") fun greet()
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allModelMethods detect: [ :each | each name = 'greet' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 2.
	self assert: (annotations allSatisfy: [ :each | each annotatedEntity == method ]).
	self assert: method annotationInstances size equals: 2.
	deprecated := annotations detect: [ :each | each annotationType name = 'Deprecated' ].
	suppress := annotations detect: [ :each | each annotationType name = 'Suppress' ].
	self assert: deprecated sourceText equals: '@Deprecated("x")'.
	self assert: suppress sourceText equals: '@Suppress("y")'.
	self assert: suppress annotationType container mooseName equals: 'kotlin'.
	^ model allAnnotationInstances
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleInterfacePropertyGetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model interface getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

interface Example {
    val greeting: String
        get() = "Hello"
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	interface := model allClasses detect: [ :each | each name = 'Example' ].
	self assert: interface isInterface.
	self assert: interface isStub not.
	self assert: model allModelMethods size equals: 1.
	getters := model allModelMethods
			select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter parentType == interface.
	self assert: (interface methods includes: getter).
	self assert: getter mooseName equals: 'com::example::Example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleObjectConstAttribute [
	<gtExample>
	<return: #FAMIXAttribute>
	| directory model attribute object stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

object Example {
	const val GREETING: String = "hi"
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allGlobalVariables size equals: 0.
	self assert: model allAttributes size equals: 1.
	attribute := model allAttributes first.
	object := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: object isKotlinObject.
	self assert: attribute name equals: 'GREETING'.
	self assert: attribute parentType == object.
	self assert: (object attributes includes: attribute).
	self assert: (attribute modifiers includes: #const).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: attribute declaredType == stringType.
	^ attribute
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleObjectInitializer [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model initializer object |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

object Example {

    init {
        // empty block
    }
    
}
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods size equals: 1.
	initializer := model allModelMethods first.
	object := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: object isKotlinObject.
	self assert: initializer name equals: '$Example'.
	self assert: initializer parentType == object.
	self assert: initializer signature equals: '$Example()'.
	^ initializer
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleObjectIsKotlinObject [
	<gtExample>
	<return: #FAMIXClass>
	| directory model object |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	object Example'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses size equals: 1.
	object := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: object isKotlinObject.
	^ object
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleObjectMethod [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model object method |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	package com.example
	
	object Example {
		fun greet() {}
	}
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	object := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: object isKotlinObject.
	self assert: model allModelMethods size equals: 1.
	method := model allModelMethods detect: [:each | each name = 'greet'].
	self assert: method parentType == object.
	self assert: (object methods includes: method).
	self assert: method mooseName equals: 'com::example::Example.greet()'.
	self assert: method sourceText equals: 'fun greet() {}'.
	^ method.
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleObjectPropertyGetter [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model object getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

object Example {
    val greeting: String
        get() {
            return "Hello"
        }
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	object := model allModelClasses detect: [ :each | each name = 'Example' ].
	self assert: object isKotlinObject.
	self assert: model allModelMethods size equals: 1.
	getters := model allModelMethods
			select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter parentType == object.
	self assert: (object methods includes: getter).
	self assert: getter mooseName equals: 'com::example::Example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelConstProperty [
	<gtExample>
	<return: #FAMIXGlobalVariable>
	| directory model variable file stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

const val name: String = "example"'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allGlobalVariables size equals: 1.
	self assert: model allAttributes size equals: 0.
	variable := model allGlobalVariables first.
	self assert: variable name equals: 'name'.
	self assert: variable parentScope mooseName equals: 'com::example'.
	self assert: variable sourceText equals: 'const val name: String = "example"'.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: variable).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: variable declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ variable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunction [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model function unitType |
	directory := self
			sourceDirectoryNamed: 'com/package'
			withFiles: {'Example.kt'
						-> 'package com.example

fun greet() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFunctions size equals: 1.
	function := model allFunctions first.
	self assert: function name equals: 'greet'.
	self assert: function container mooseName equals: 'com::example'.
	self assert: function sourceText equals: 'fun greet() {}'.
	unitType := model allTypes detect: [ :each | each name = 'Unit' ].
	self assert: function declaredType == unitType.
	self assert: unitType isStub.
	self assert: unitType container mooseName equals: 'kotlin'.
	^ function
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunctionAnnotation [
	<gtExample>
	<return: #FAMIXAnnotationInstance>
	| directory model function annotations annotation |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

@Deprecated("Use hello") fun greet() {}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	annotations := model allWithType: FAMIXAnnotationInstance.
	self assert: annotations size equals: 1.
	annotation := annotations first.
	self assert: annotation annotatedEntity == function.
	self assert: (function annotationInstances includes: annotation).
	self assert: annotation sourceText equals: '@Deprecated("Use hello")'.
	self assert: annotation annotationType name equals: 'Deprecated'.
	self assert: annotation annotationType container mooseName equals: 'kotlin'.
	^ annotation
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunctionGenericReturnType [
	<gtExample>
	<return: #FAMIXMethod>
	| directory model method listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example
        
        fun names(): List<String> {
        		return emptyList()
        }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	method := model allFunctions detect: [ :each | each name = 'names' ].
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: method declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ method
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunctionLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model function local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

fun greet(): String {
	val greeting: String = "Hello"
	return greeting
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	self assert: local name equals: 'greeting'.
	self assert: local parentBehaviouralEntity == function.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunctionParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model function parameter stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'package com.example

fun greet(message: String) {}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	self assert: function parameters size equals: 1.
	parameter := function parameters first.
	self assert: parameter name equals: 'message'.
	self assert: parameter parentBehaviouralEntity == function.
	self assert: parameter sourceText equals: 'message: String'.
	self assert: ((model allWithType: FAMIXParameter) includes: parameter).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: parameter declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	self assert: function signature equals: 'greet(String)'.
	self assert: function mooseName equals: 'com::example.greet(String)'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelFunctionReturnType [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model function stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

fun greet(): String {
	return "Hello"
}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: function declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ function
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelProperty [
	<gtExample>
	<return: #FAMIXGlobalVariable>
	| directory model variable file stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

val name: String = "example"'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allGlobalVariables size equals: 1.
	self assert: model allAttributes size equals: 0.
	variable := model allGlobalVariables first.
	self assert: variable name equals: 'name'.
	self assert: variable parentScope mooseName equals: 'com::example'.
	self assert: variable sourceText equals: 'val name: String = "example"'.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: variable).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: variable declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ variable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertyExpressionGetter [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

val greeting: String
    get() = "Hello"'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods isEmpty.
	getters := model allFunctions select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter container mooseName equals: 'com::example'.
	self assert: getter mooseName equals: 'com::example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertyGenericType [
	<gtExample>
	<return: #FAMIXGlobalVariable>
	| directory model variable listType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
        package com.example

        val names: List<String> = emptyList()
        '} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	variable := model allGlobalVariables detect: [ :each | each name = 'names' ].
	listType := model allTypes detect: [ :each | each name = 'List' ].
	self
		assert: (model allTypes noneSatisfy: [ :each | each name includesSubstring: '<' ]).
	self assert: variable declaredType == listType.
	self assert: listType isStub.
	self assert: listType mooseName equals: 'kotlin::collections::List'.
	^ variable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertyGetter [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model getters getter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

val greeting: String
    get() {
        return "Hello"
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods isEmpty.
	getters := model allFunctions select: [ :each | each name = 'greeting.get' ].
	self assert: getters size equals: 1.
	getter := getters first.
	self assert: getter container mooseName equals: 'com::example'.
	self assert: getter mooseName equals: 'com::example.greeting.get()'.
	^ getter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertyGetterDestructuringDeclaration [
	<gtExample>
	<return: #Collection>
	| directory model getter localVariables |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

val greeting: String
    get() {
        val (a, b) = Pair("Hello", "World")
        return a + b
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	getter := model allFunctions detect: [ :each | each name = 'greeting.get' ].
	self
		assert: (model allGlobalVariables
				noneSatisfy: [ :each | #('a' 'b') includes: each name ]).
	localVariables := model allLocalVariables.
	self
		assert: (localVariables collect: [ :each | each name ]) asSet
		equals: #('a' 'b') asSet.
	self
		assert: (localVariables allSatisfy: [ :each | each parentBehaviouralEntity == getter ]).
	^ localVariables
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertyGetterLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model getter local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

val greeting: String
    get() {
        val prefix: String = "Hello"
        return prefix
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: (model allGlobalVariables noneSatisfy: [ :each | each name = 'prefix' ]).
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	getter := model allFunctions detect: [ :each | each name = 'greeting.get' ].
	self assert: local name equals: 'prefix'.
	self assert: local parentBehaviouralEntity == getter.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertySetter [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model setters setter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

var greeting: String = "Hello"
    set(value) {
        field = value
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelMethods isEmpty.
	setters := model allFunctions select: [ :each | each name = 'greeting.set' ].
	self assert: setters size equals: 1.
	setter := setters first.
	self assert: setter container mooseName equals: 'com::example'.
	^ setter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertySetterLocalVariable [
	<gtExample>
	<return: #FAMIXLocalVariable>
	| directory model setter local stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

var greeting: String = "Hello"
    set(value) {
        val trimmed: String = value.trim()
        field = trimmed
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: (model allGlobalVariables noneSatisfy: [ :each | each name = 'trimmed' ]).
	self assert: model allLocalVariables size equals: 1.
	local := model allLocalVariables first.
	setter := model allFunctions detect: [ :each | each name = 'greeting.set' ].
	self assert: local name equals: 'trimmed'.
	self assert: local parentBehaviouralEntity == setter.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: local declaredType == stringType.
	^ local
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> singleTopLevelPropertySetterParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model setter parameter |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> 'package com.example

var greeting: String = "Hello"
    set(value) {
        field = value
    }'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	setter := model allFunctions detect: [ :each | each name = 'greeting.set' ].
	self assert: setter parameters size equals: 1.
	parameter := setter parameters first.
	self assert: parameter name equals: 'value'.
	self assert: parameter parentBehaviouralEntity == setter.
	self assert: parameter sourceText equals: 'value'.
	self assert: ((model allWithType: FAMIXParameter) includes: parameter).
	^ parameter
]

{ #category : 'examples - support' }
GtSmaCCKotlinExamples >> sourceDirectoryNamed: aString withFiles: aDictionary [
	| sourceDirectory directory |
	sourceDirectory:= FileSystem memory root / 'src'.
	sourceDirectory ensureCreateDirectory.
	directory := sourceDirectory / aString.
	directory ensureCreateDirectory.
	aDictionary
		keysAndValuesDo: [ :path :source | 
			| file |
			file := directory / path.
			file writeStreamDo: [ :stream | stream nextPutAll: source ] ].
	^ sourceDirectory
]

{ #category : 'examples - support' }
GtSmaCCKotlinExamples >> sourceDirectoryWithFiles: aDictionary [
	| sourceDirectory |
	sourceDirectory := FileSystem memory root / 'src'.
	sourceDirectory ensureCreateDirectory.
	aDictionary
		keysAndValuesDo: [ :path :source | 
			| file |
			file := sourceDirectory resolveString: path.
			file parent ensureCreateDirectory.
			file writeStreamDo: [ :stream | stream nextPutAll: source ] ].
	^ sourceDirectory
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> superTypeForwardReference [
	<gtExample>
	<return: #FAMIXInheritance>
	| directory model inheritance classA classB |
	directory := self
			sourceDirectoryWithFiles: {'a/A.kt' -> 'package a

import b.B

class A : B()
'.
					'b/B.kt' -> 'package b

open class B
'} asDictionary.
	self
		assert: (KotlinParser sourceFilesIn: directory) first basename
		equals: 'A.kt'.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allInheritanceDefinitions size equals: 1.
	inheritance := model allInheritanceDefinitions first.
	classA := model allModelClasses detect: [ :each | each name = 'A' ].
	classB := model allModelClasses detect: [ :each | each name = 'B' ].
	self assert: inheritance subclass == classA.
	self assert: inheritance superclass == classB.
	self assert: inheritance sourceText equals: 'B'.
	^ inheritance
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> topLevelConstPropertyWithoutPackage [
	<gtExample>
	<return: #FAMIXGlobalVariable>
	| directory model variable file stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'const val name: String = "example"'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allGlobalVariables size equals: 1.
	self assert: model allAttributes size equals: 0.
	variable := model allGlobalVariables first.
	self assert: variable name equals: 'name'.
	self assert: variable parentScope isNil.
	self assert: variable sourceText equals: 'const val name: String = "example"'.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: variable).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: variable declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ variable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> topLevelFunctionReturningObjectExpression [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model greeter greet |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Greeter.kt'
						-> 'package com.example

interface Greeter {
    fun greet()
}

fun greeter(): Greeter = object : Greeter {
    override fun greet() {}
}'}
					asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allModelClasses isEmpty.
	greeter := model allFunctions detect: [ :each | each name = 'greeter' ].
	greet := model allFunctions detect: [ :each | each name = 'greet' ].
	self assert: greet container == greeter.
	^ greet
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> topLevelFunctionWithoutPackage [
	<gtExample>
	<return: #FAMIXFunction>
	| directory model function |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'fun greet() {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFunctions size equals: 1.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	self assert: function container isNil.
	^ function
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> topLevelFunctionWithoutPackageParameter [
	<gtExample>
	<return: #FAMIXParameter>
	| directory model function parameter stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'fun greet(message: String) {}'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	function := model allFunctions detect: [ :each | each name = 'greet' ].
	self assert: function parameters size equals: 1.
	parameter := function parameters first.
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: parameter declaredType == stringType.
	self assert: stringType container mooseName equals: 'kotlin'.
	self assert: function signature equals: 'greet(String)'.
	^ parameter
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> topLevelPropertyWithoutPackage [
	<gtExample>
	<return: #FAMIXGlobalVariable>
	| directory model variable file stringType |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt' -> 'val name: String = "example"'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allGlobalVariables size equals: 1.
	self assert: model allAttributes size equals: 0.
	variable := model allGlobalVariables first.
	self assert: variable name equals: 'name'.
	self assert: variable parentScope isNil.
	self assert: variable sourceText equals: 'val name: String = "example"'.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	self assert: (file entities includes: variable).
	stringType := model allTypes detect: [ :each | each name = 'String' ].
	self assert: variable declaredType == stringType.
	self assert: stringType isStub.
	self assert: stringType container mooseName equals: 'kotlin'.
	^ variable
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> twoClassesFileEntities [
	<gtExample>
	<return: #FAMIXFile>
	| directory model file first second |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'Example.kt'
						-> '
	class First
	
	class Second
	'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self assert: model allFiles size equals: 1.
	file := model allFiles detect: [ :each | each name = 'Example.kt' ].
	first := model allModelClasses detect: [ :each | each name = 'First' ].
	self assert: file entities size equals: 2.
	self assert: file entities first == first.
	self assert: (first containerFiles includes: file).
	second := model allModelClasses detect: [:each | each name = 'Second'].
	self assert: file entities second == second.
	self assert: (second containerFiles includes: file).
	^ file.
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> twoClassesSameFileNamespace [
	<gtExample>
	<return: #FAMIXNamespace>
	| directory model first second |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'First.kt'
						-> '
			package com.example

 		 class First
 		 
 		 class Second
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self
		assert: (model allModelNamespaces collect: #mooseName) asArray sorted
		equals: #('com::example').
	self
		assert: (model allNamespaces select: [ :each | each mooseName = 'com' ]) size
		equals: 1.
	self
		assert: (model allNamespaces select: [ :each | each mooseName = 'com::example' ]) size
		equals: 1.
	first := model allModelClasses detect: [ :each | each name = 'First' ].
	second := model allModelClasses detect: [ :each | each name = 'Second' ].
	self assert: first container == second container.
	^ first container
]

{ #category : 'examples' }
GtSmaCCKotlinExamples >> twoClassesSamePackageNamespace [
	<gtExample>
	<return: #FAMIXNamespace>
	| directory model first second |
	directory := self
			sourceDirectoryNamed: 'com/example'
			withFiles: {'First.kt'
						-> '
			package com.example

 		 class First
'.
					'Second.kt'
						-> '
			package com.example
			
			class Second
'} asDictionary.
	model := GtSmaCCKotlinImporter new
			baseDirectory: directory;
			buildKotlinModel.
	self
		assert: (model allModelNamespaces collect: #mooseName) asArray sorted
		equals: #('com::example').
	self
		assert: (model allNamespaces select: [ :each | each mooseName = 'com' ]) size
		equals: 1.
	self
		assert: (model allNamespaces select: [ :each | each mooseName = 'com::example' ]) size
		equals: 1.
	first := model allModelClasses detect: [ :each | each name = 'First' ].
	second := model allModelClasses detect: [ :each | each name = 'Second' ].
	self assert: first container == second container.
	^ first container.
]
