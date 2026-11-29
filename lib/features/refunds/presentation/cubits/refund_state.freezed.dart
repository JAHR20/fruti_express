// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refund_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RefundState {

 List<OrderRefund> get refunds; bool get isLoading; bool get isSubmitting; String? get errorMessage; RefundResult? get lastResult;
/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundStateCopyWith<RefundState> get copyWith => _$RefundStateCopyWithImpl<RefundState>(this as RefundState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefundState&&const DeepCollectionEquality().equals(other.refunds, refunds)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.lastResult, lastResult) || other.lastResult == lastResult));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(refunds),isLoading,isSubmitting,errorMessage,lastResult);

@override
String toString() {
  return 'RefundState(refunds: $refunds, isLoading: $isLoading, isSubmitting: $isSubmitting, errorMessage: $errorMessage, lastResult: $lastResult)';
}


}

/// @nodoc
abstract mixin class $RefundStateCopyWith<$Res>  {
  factory $RefundStateCopyWith(RefundState value, $Res Function(RefundState) _then) = _$RefundStateCopyWithImpl;
@useResult
$Res call({
 List<OrderRefund> refunds, bool isLoading, bool isSubmitting, String? errorMessage, RefundResult? lastResult
});


$RefundResultCopyWith<$Res>? get lastResult;

}
/// @nodoc
class _$RefundStateCopyWithImpl<$Res>
    implements $RefundStateCopyWith<$Res> {
  _$RefundStateCopyWithImpl(this._self, this._then);

  final RefundState _self;
  final $Res Function(RefundState) _then;

/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? refunds = null,Object? isLoading = null,Object? isSubmitting = null,Object? errorMessage = freezed,Object? lastResult = freezed,}) {
  return _then(_self.copyWith(
refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as List<OrderRefund>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,lastResult: freezed == lastResult ? _self.lastResult : lastResult // ignore: cast_nullable_to_non_nullable
as RefundResult?,
  ));
}
/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefundResultCopyWith<$Res>? get lastResult {
    if (_self.lastResult == null) {
    return null;
  }

  return $RefundResultCopyWith<$Res>(_self.lastResult!, (value) {
    return _then(_self.copyWith(lastResult: value));
  });
}
}


/// Adds pattern-matching-related methods to [RefundState].
extension RefundStatePatterns on RefundState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefundState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefundState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefundState value)  $default,){
final _that = this;
switch (_that) {
case _RefundState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefundState value)?  $default,){
final _that = this;
switch (_that) {
case _RefundState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<OrderRefund> refunds,  bool isLoading,  bool isSubmitting,  String? errorMessage,  RefundResult? lastResult)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefundState() when $default != null:
return $default(_that.refunds,_that.isLoading,_that.isSubmitting,_that.errorMessage,_that.lastResult);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<OrderRefund> refunds,  bool isLoading,  bool isSubmitting,  String? errorMessage,  RefundResult? lastResult)  $default,) {final _that = this;
switch (_that) {
case _RefundState():
return $default(_that.refunds,_that.isLoading,_that.isSubmitting,_that.errorMessage,_that.lastResult);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<OrderRefund> refunds,  bool isLoading,  bool isSubmitting,  String? errorMessage,  RefundResult? lastResult)?  $default,) {final _that = this;
switch (_that) {
case _RefundState() when $default != null:
return $default(_that.refunds,_that.isLoading,_that.isSubmitting,_that.errorMessage,_that.lastResult);case _:
  return null;

}
}

}

/// @nodoc


class _RefundState implements RefundState {
  const _RefundState({final  List<OrderRefund> refunds = const [], this.isLoading = false, this.isSubmitting = false, this.errorMessage, this.lastResult}): _refunds = refunds;
  

 final  List<OrderRefund> _refunds;
@override@JsonKey() List<OrderRefund> get refunds {
  if (_refunds is EqualUnmodifiableListView) return _refunds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_refunds);
}

@override@JsonKey() final  bool isLoading;
@override@JsonKey() final  bool isSubmitting;
@override final  String? errorMessage;
@override final  RefundResult? lastResult;

/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundStateCopyWith<_RefundState> get copyWith => __$RefundStateCopyWithImpl<_RefundState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefundState&&const DeepCollectionEquality().equals(other._refunds, _refunds)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.lastResult, lastResult) || other.lastResult == lastResult));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_refunds),isLoading,isSubmitting,errorMessage,lastResult);

@override
String toString() {
  return 'RefundState(refunds: $refunds, isLoading: $isLoading, isSubmitting: $isSubmitting, errorMessage: $errorMessage, lastResult: $lastResult)';
}


}

/// @nodoc
abstract mixin class _$RefundStateCopyWith<$Res> implements $RefundStateCopyWith<$Res> {
  factory _$RefundStateCopyWith(_RefundState value, $Res Function(_RefundState) _then) = __$RefundStateCopyWithImpl;
@override @useResult
$Res call({
 List<OrderRefund> refunds, bool isLoading, bool isSubmitting, String? errorMessage, RefundResult? lastResult
});


@override $RefundResultCopyWith<$Res>? get lastResult;

}
/// @nodoc
class __$RefundStateCopyWithImpl<$Res>
    implements _$RefundStateCopyWith<$Res> {
  __$RefundStateCopyWithImpl(this._self, this._then);

  final _RefundState _self;
  final $Res Function(_RefundState) _then;

/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? refunds = null,Object? isLoading = null,Object? isSubmitting = null,Object? errorMessage = freezed,Object? lastResult = freezed,}) {
  return _then(_RefundState(
refunds: null == refunds ? _self._refunds : refunds // ignore: cast_nullable_to_non_nullable
as List<OrderRefund>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,lastResult: freezed == lastResult ? _self.lastResult : lastResult // ignore: cast_nullable_to_non_nullable
as RefundResult?,
  ));
}

/// Create a copy of RefundState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefundResultCopyWith<$Res>? get lastResult {
    if (_self.lastResult == null) {
    return null;
  }

  return $RefundResultCopyWith<$Res>(_self.lastResult!, (value) {
    return _then(_self.copyWith(lastResult: value));
  });
}
}

// dart format on
