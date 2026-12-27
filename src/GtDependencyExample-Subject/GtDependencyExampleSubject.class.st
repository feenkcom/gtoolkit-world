"
Dummy class for dependency analyzer examples. Its dependencies violate the rules of the package manifest on purpose.
"
Class {
	#name : #GtDependencyExampleSubject,
	#superclass : #GtDependencyExampleUsedObject,
	#category : #'GtDependencyExample-Subject'
}

{ #category : #accessing }
GtDependencyExampleSubject >> newForbiddenObject [
	^ GtDependencyExampleForbiddenObject new
]

{ #category : #accessing }
GtDependencyExampleSubject >> newUndeclaredObject [
	^ GtDependencyExampleUndeclaredObject new
]

{ #category : #accessing }
GtDependencyExampleSubject >> newUsedObject [
	^ GtDependencyExampleUsedObject new
]
