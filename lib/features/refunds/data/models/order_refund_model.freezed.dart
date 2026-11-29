// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_refund_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderRefundModel {

 String get id;@JsonKey(name: 'order_id') String get orderId; int get amount; String get reason; String? get note; String get status;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'resolved_at') DateTime? get resolvedAt;
/// Create a copy of OrderRefundModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderRefundModelCopyWith<OrderRefundModel> get copyWith => _$OrderRefundModelCopyWithImpl<OrderRefundModel>(this as OrderRefundModel, _$identity);

  /// Serializes this OrderRefundModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderRefundModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,amount,reason,note,status,createdAt,resolvedAt);

@override
String toString() {
  return 'OrderRefundModel(id: $id, orderId: $orderId, amount: $amount, reason: $reason, note: $note, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class $OrderRefundModelCopyWith<$Res>  {
  factory $OrderRefundModelCopyWith(OrderRefundModel value, $Res Function(OrderRefundModel) _then) = _$OrderRefundModelCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId, int amount, String reason, String? note, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'resolved_at') DateTime? resolvedAt
});




}
/// @nodoc
class _$OrderRefundModelCopyWithImpl<$Res>
    implements $OrderRefundModelCopyWith<$Res> {
  _$OrderRefundModelCopyWithImpl(this._self, this._then);

  final OrderRefundModel _self;
  final $Res Function(OrderRefundModel) _then;

/// Create a copy of OrderRefundModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? reason = null,Object? note = freezed,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderRefundModel].
extension OrderRefundModelPatterns on OrderRefundModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderRefundModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderRefundModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderRefundModel value)  $default,){
final _that = this;
switch (_that) {
case _OrderRefundModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderRefundModel value)?  $default,){
final _that = this;
switch (_that) {
case _OrderRefundModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId,  int amount,  String reason,  String? note,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderRefundModel() when $default != null:
return $default(_that.id,_that.orderId,_that.amount,_that.reason,_that.note,_that.status,_that.createdAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'order_id')  String orderId,  int amount,  String reason,  String? note,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _OrderRefundModel():
return $default(_that.id,_that.orderId,_that.amount,_that.reason,_that.note,_that.status,_that.createdAt,_that.resolvedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'order_id')  String orderId,  int amount,  String reason,  String? note,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'resolved_at')  DateTime? resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderRefundModel() when $default != null:
return $default(_that.id,_that.orderId,_that.amount,_that.reason,_that.note,_that.status,_that.createdAt,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderRefundModel extends OrderRefundModel {
  const _OrderRefundModel({required this.id, @JsonKey(name: 'order_id') required this.orderId, required this.amount, required this.reason, this.note, required this.status, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'resolved_at') this.resolvedAt}): super._();
  factory _OrderRefundModel.fromJson(Map<String, dynamic> json) => _$OrderRefundModelFromJson(json);

@override final  String id;
@override@JsonKey(name: 'order_id') final  String orderId;
@override final  int amount;
@override final  String reason;
@override final  String? note;
@override final  String status;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'resolved_at') final  DateTime? resolvedAt;

/// Create a copy of OrderRefundModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderRefundModelCopyWith<_OrderRefundModel> get copyWith => __$OrderRefundModelCopyWithImpl<_OrderRefundModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderRefundModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderRefundModel&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,orderId,amount,reason,note,status,createdAt,resolvedAt);

@override
String toString() {
  return 'OrderRefundModel(id: $id, orderId: $orderId, amount: $amount, reason: $reason, note: $note, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$OrderRefundModelCopyWith<$Res> implements $OrderRefundModelCopyWith<$Res> {
  factory _$OrderRefundModelCopyWith(_OrderRefundModel value, $Res Function(_OrderRefundModel) _then) = __$OrderRefundModelCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'order_id') String orderId, int amount, String reason, String? note, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'resolved_at') DateTime? resolvedAt
});




}
/// @nodoc
class __$OrderRefundModelCopyWithImpl<$Res>
    implements _$OrderRefundModelCopyWith<$Res> {
  __$OrderRefundModelCopyWithImpl(this._self, this._then);

  final _OrderRefundModel _self;
  final $Res Function(_OrderRefundModel) _then;

/// Create a copy of OrderRefundModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? reason = null,Object? note = freezed,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(_OrderRefundModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
