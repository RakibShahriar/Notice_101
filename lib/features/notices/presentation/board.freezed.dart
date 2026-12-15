// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'board.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Board {

 List<Notice> get items; Set<String> get pending; bool get busy; bool get failed; bool get unread; String? get open; Category? get category; ({String key, Future<void> Function() retry,})? get alert;
/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BoardCopyWith<Board> get copyWith => _$BoardCopyWithImpl<Board>(this as Board, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Board;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Board&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.failed, _this.failed) || other.failed == _this.failed)&&(identical(other.unread, _this.unread) || other.unread == _this.unread)&&(identical(other.open, _this.open) || other.open == _this.open)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.alert, _this.alert) || other.alert == _this.alert));
}


@override
int get hashCode {
  final _this = this as Board;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.pending),_this.busy,_this.failed,_this.unread,_this.open,_this.category,_this.alert);
}

@override
String toString() {
  final _this = this as Board;
  return 'Board(items: ${_this.items}, pending: ${_this.pending}, busy: ${_this.busy}, failed: ${_this.failed}, unread: ${_this.unread}, open: ${_this.open}, category: ${_this.category}, alert: ${_this.alert})';
}


}

/// @nodoc
abstract mixin class $BoardCopyWith<$Res>  {
  factory $BoardCopyWith(Board value, $Res Function(Board) _then) = _$BoardCopyWithImpl;
@useResult
$Res call({
 List<Notice> items, Set<String> pending, bool busy, bool failed, bool unread, String? open, Category? category, ({String key, Future<void> Function() retry,})? alert
});




}
/// @nodoc
class _$BoardCopyWithImpl<$Res>
    implements $BoardCopyWith<$Res> {
  _$BoardCopyWithImpl(this._self, this._then);

  final Board _self;
  final $Res Function(Board) _then;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? pending = null,Object? busy = null,Object? failed = null,Object? unread = null,Object? open = freezed,Object? category = freezed,Object? alert = freezed,}) {
  return _then(Board(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Notice>,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Set<String>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as bool,open: freezed == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as ({String key, Future<void> Function() retry,})?,
  ));
}

}


/// Adds pattern-matching-related methods to [Board].
extension BoardPatterns on Board {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Board value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Board value)  $default,){
final _that = this;
switch (_that) {
case _Board():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Board value)?  $default,){
final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Notice> items,  Set<String> pending,  bool busy,  bool failed,  bool unread,  String? open,  Category? category,  ({String key, Future<void> Function() retry,})? alert)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that.items,_that.pending,_that.busy,_that.failed,_that.unread,_that.open,_that.category,_that.alert);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Notice> items,  Set<String> pending,  bool busy,  bool failed,  bool unread,  String? open,  Category? category,  ({String key, Future<void> Function() retry,})? alert)  $default,) {final _that = this;
switch (_that) {
case _Board():
return $default(_that.items,_that.pending,_that.busy,_that.failed,_that.unread,_that.open,_that.category,_that.alert);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Notice> items,  Set<String> pending,  bool busy,  bool failed,  bool unread,  String? open,  Category? category,  ({String key, Future<void> Function() retry,})? alert)?  $default,) {final _that = this;
switch (_that) {
case _Board() when $default != null:
return $default(_that.items,_that.pending,_that.busy,_that.failed,_that.unread,_that.open,_that.category,_that.alert);case _:
  return null;

}
}

}

/// @nodoc


class _Board extends Board {
  const _Board({ List<Notice> items = const [],  Set<String> pending = const {}, this.busy = false, this.failed = false, this.unread = false, this.open, this.category, this.alert}): _items = items,_pending = pending,super._();
  

 final  List<Notice> _items;
@override@JsonKey() List<Notice> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Set<String> _pending;
@override@JsonKey() Set<String> get pending {
  if (_pending is EqualUnmodifiableSetView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pending);
}

@override@JsonKey() final  bool busy;
@override@JsonKey() final  bool failed;
@override@JsonKey() final  bool unread;
@override final  String? open;
@override final  Category? category;
@override final  ({String key, Future<void> Function() retry,})? alert;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BoardCopyWith<_Board> get copyWith => __$BoardCopyWithImpl<_Board>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Board&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.failed, failed) || other.failed == failed)&&(identical(other.unread, unread) || other.unread == unread)&&(identical(other.open, open) || other.open == open)&&(identical(other.category, category) || other.category == category)&&(identical(other.alert, alert) || other.alert == alert));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_pending),busy,failed,unread,open,category,alert);
}

@override
String toString() {
    return 'Board(items: $items, pending: $pending, busy: $busy, failed: $failed, unread: $unread, open: $open, category: $category, alert: $alert)';
}


}

/// @nodoc
abstract mixin class _$BoardCopyWith<$Res> implements $BoardCopyWith<$Res> {
  factory _$BoardCopyWith(_Board value, $Res Function(_Board) _then) = __$BoardCopyWithImpl;
@override @useResult
$Res call({
 List<Notice> items, Set<String> pending, bool busy, bool failed, bool unread, String? open, Category? category, ({String key, Future<void> Function() retry,})? alert
});




}
/// @nodoc
class __$BoardCopyWithImpl<$Res>
    implements _$BoardCopyWith<$Res> {
  __$BoardCopyWithImpl(this._self, this._then);

  final _Board _self;
  final $Res Function(_Board) _then;

/// Create a copy of Board
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? pending = null,Object? busy = null,Object? failed = null,Object? unread = null,Object? open = freezed,Object? category = freezed,Object? alert = freezed,}) {
  return _then(_Board(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Notice>,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Set<String>,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as bool,open: freezed == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as Category?,alert: freezed == alert ? _self.alert : alert // ignore: cast_nullable_to_non_nullable
as ({String key, Future<void> Function() retry,})?,
  ));
}


}

// dart format on
