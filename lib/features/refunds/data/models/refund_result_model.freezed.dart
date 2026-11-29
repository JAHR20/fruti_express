// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'refund_result_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RefundResultModel {

 String get result;@JsonKey(name: 'refund_id') String get refundId; String? get message;
/// Create a copy of RefundResultModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RefundResultModelCopyWith<RefundResultModel> get copyWith => _$RefundResultModelCopyWithImpl<RefundResultModel>(this as RefundResultModel, _$identity);

  /// Serializes this RefundResultModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RefundResultModel&&(identical(other.result, result) || other.result == result)&&(identical(other.refundId, refundId) || other.refundId == refundId)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,refundId,message);

@override
String toString() {
  return 'RefundResultModel(result: $result, refundId: $refundId, message: $message)';
}


}

/// @nodoc
abstract mixin class $RefundResultModelCopyWith<$Res>  {
  factory $RefundResultModelCopyWith(RefundResultModel value, $Res Function(RefundResultModel) _then) = _$RefundResultModelCopyWithImpl;
@useResult
$Res call({
 String result,@JsonKey(name: 'refund_id') String refundId, String? message
});




}
/// @nodoc
class _$RefundResultModelCopyWithImpl<$Res>
    implements $RefundResultModelCopyWith<$Res> {
  _$RefundResultModelCopyWithImpl(this._self, this._then);

  final RefundResultModel _self;
  final $Res Function(RefundResultModel) _then;

/// Create a copy of RefundResultModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? result = null,Object? refundId = null,Object? message = freezed,}) {
  return _then(_self.copyWith(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String,refundId: null == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RefundResultModel].
extension RefundResultModelPatterns on RefundResultModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RefundResultModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RefundResultModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RefundResultModel value)  $default,){
final _that = this;
switch (_that) {
case _RefundResultModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RefundResultModel value)?  $default,){
final _that = this;
switch (_that) {
case _RefundResultModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String result, @JsonKey(name: 'refund_id')  String refundId,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RefundResultModel() when $default != null:
return $default(_that.result,_that.refundId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String result, @JsonKey(name: 'refund_id')  String refundId,  String? message)  $default,) {final _that = this;
switch (_that) {
case _RefundResultModel():
return $default(_that.result,_that.refundId,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String result, @JsonKey(name: 'refund_id')  String refundId,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _RefundResultModel() when $default != null:
return $default(_that.result,_that.refundId,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RefundResultModel extends RefundResultModel {
  const _RefundResultModel({required this.result, @JsonKey(name: 'refund_id') required this.refundId, this.message}): super._();
  factory _RefundResultModel.fromJson(Map<String, dynamic> json) => _$RefundResultModelFromJson(json);

@override final  String result;
@override@JsonKey(name: 'refund_id') final  String refundId;
@override final  String? message;

/// Create a copy of RefundResultModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RefundResultModelCopyWith<_RefundResultModel> get copyWith => __$RefundResultModelCopyWithImpl<_RefundResultModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RefundResultModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RefundResultModel&&(identical(other.result, result) || other.result == result)&&(identical(other.refundId, refundId) || other.refundId == refundId)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,result,refundId,message);

@override
String toString() {
  return 'RefundResultModel(result: $result, refundId: $refundId, message: $message)';
}


}

/// @nodoc
abstract mixin class _$RefundResultModelCopyWith<$Res> implements $RefundResultModelCopyWith<$Res> {
  factory _$RefundResultModelCopyWith(_RefundResultModel value, $Res Function(_RefundResultModel) _then) = __$RefundResultModelCopyWithImpl;
@override @useResult
$Res call({
 String result,@JsonKey(name: 'refund_id') String refundId, String? message
});




}
/// @nodoc
class __$RefundResultModelCopyWithImpl<$Res>
    implements _$RefundResultModelCopyWith<$Res> {
  __$RefundResultModelCopyWithImpl(this._self, this._then);

  final _RefundResultModel _self;
  final $Res Function(_RefundResultModel) _then;

/// Create a copy of RefundResultModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? result = null,Object? refundId = null,Object? message = freezed,}) {
  return _then(_RefundResultModel(
result: null == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String,refundId: null == refundId ? _self.refundId : refundId // ignore: cast_nullable_to_non_nullable
as String,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
