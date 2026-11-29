// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refund_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RefundResult {

 String get refundId; RefundOutcome get outcome; String? get message;
/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundResultCopyWith<RefundResult> get copyWith => _$RefundResultCopyWithImpl<RefundResult>(this as RefundResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefundResult&&(identical(other.refundId, refundId) || other.refundId == refundId)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,refundId,outcome,message);

@override
String toString() {
  return 'RefundResult(refundId: $refundId, outcome: $outcome, message: $message)';
}


}

/// @nodoc
abstract mixin class $RefundResultCopyWith<$Res>  {
  factory $RefundResultCopyWith(RefundResult value, $Res Function(RefundResult) _then) = _$RefundResultCopyWithImpl;
@useResult
$Res call({
 String refundId, RefundOutcome outcome, String? message
});




}
/// @nodoc
class _$RefundResultCopyWithImpl<$Res>
    implements $RefundResultCopyWith<$Res> {
  _$RefundResultCopyWithImpl(this._self, this._then);

  final RefundResult _self;
  final $Res Function(RefundResult) _then;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? refundId = null,Object? outcome = null,Object? message = freezed,}) {
  return _then(_self.copyWith(
refundId: null == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as RefundOutcome,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RefundResult].
extension RefundResultPatterns on RefundResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefundResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefundResult value)  $default,){
final _that = this;
switch (_that) {
case _RefundResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefundResult value)?  $default,){
final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String refundId,  RefundOutcome outcome,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
return $default(_that.refundId,_that.outcome,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String refundId,  RefundOutcome outcome,  String? message)  $default,) {final _that = this;
switch (_that) {
case _RefundResult():
return $default(_that.refundId,_that.outcome,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String refundId,  RefundOutcome outcome,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _RefundResult() when $default != null:
return $default(_that.refundId,_that.outcome,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _RefundResult implements RefundResult {
  const _RefundResult({required this.refundId, required this.outcome, this.message});
  

@override final  String refundId;
@override final  RefundOutcome outcome;
@override final  String? message;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundResultCopyWith<_RefundResult> get copyWith => __$RefundResultCopyWithImpl<_RefundResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefundResult&&(identical(other.refundId, refundId) || other.refundId == refundId)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,refundId,outcome,message);

@override
String toString() {
  return 'RefundResult(refundId: $refundId, outcome: $outcome, message: $message)';
}


}

/// @nodoc
abstract mixin class _$RefundResultCopyWith<$Res> implements $RefundResultCopyWith<$Res> {
  factory _$RefundResultCopyWith(_RefundResult value, $Res Function(_RefundResult) _then) = __$RefundResultCopyWithImpl;
@override @useResult
$Res call({
 String refundId, RefundOutcome outcome, String? message
});




}
/// @nodoc
class __$RefundResultCopyWithImpl<$Res>
    implements _$RefundResultCopyWith<$Res> {
  __$RefundResultCopyWithImpl(this._self, this._then);

  final _RefundResult _self;
  final $Res Function(_RefundResult) _then;

/// Create a copy of RefundResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? refundId = null,Object? outcome = null,Object? message = freezed,}) {
  return _then(_RefundResult(
refundId: null == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String,outcome: null == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as RefundOutcome,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
