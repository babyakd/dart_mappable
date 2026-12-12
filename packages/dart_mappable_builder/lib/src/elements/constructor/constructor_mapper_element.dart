import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import '../../utils.dart';

class ConstructorMapperElement {
  const ConstructorMapperElement(this.element, this.node);

  final ConstructorElement? element;
  final AstNode? node;

  static Future<ConstructorMapperElement> fromClass(
    ClassElement element,
    LibraryElement library,
  ) async {
    var constructor = getConstructorFor(element, library);
    return ConstructorMapperElement.from(constructor);
  }

  static Future<ConstructorMapperElement> from(
    ConstructorElement? constructor,
  ) async {
    var node = await constructor?.getResolvedNode();
    return ConstructorMapperElement(constructor, node);
  }
}

ConstructorElement? getConstructorFor(
  ClassElement element,
  LibraryElement library,
) {
  var annotated =
      element.constructors
          .where((c) => c.isAccessibleIn(library))
          .where(constructorChecker.hasAnnotationOf)
          .firstOrNull;
  if (annotated != null) return annotated;

  var constructors = element.constructors.where((c) => !c.isPrivate);
  return constructors.where((c) => c.isPrimary).firstOrNull ??
      constructors.where((c) => !classChecker.hasAnnotationOf(c)).firstOrNull;
}
