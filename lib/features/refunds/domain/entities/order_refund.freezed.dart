// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_refund.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderRefund {

 String get id; String get orderId; int get amount;// centavos
 RefundReason get reason; String? get note; RefundStatus get status; DateTime get createdAt; DateTime? get resolvedAt;
/// Create a copy of OrderRefund
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderRefundCopyWith<OrderRefund> get copyWith => _$OrderRefundCopyWithImpl<OrderRefund>(this as OrderRefund, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderRefund&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,orderId,amount,reason,note,status,createdAt,resolvedAt);

@override
String toString() {
  return 'OrderRefund(id: $id, orderId: $orderId, amount: $amount, reason: $reason, note: $note, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class $OrderRefundCopyWith<$Res>  {
  factory $OrderRefundCopyWith(OrderRefund value, $Res Function(OrderRefund) _then) = _$OrderRefundCopyWithImpl;
@useResult
$Res call({
 String id, String orderId, int amount, RefundReason reason, String? note, RefundStatus status, DateTime createdAt, DateTime? resolvedAt
});




}
/// @nodoc
class _$OrderRefundCopyWithImpl<$Res>
    implements $OrderRefundCopyWith<$Res> {
  _$OrderRefundCopyWithImpl(this._self, this._then);

  final OrderRefund _self;
  final $Res Function(OrderRefund) _then;

/// Create a copy of OrderRefund
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? reason = null,Object? note = freezed,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RefundReason,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RefundStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderRefund].
extension OrderRefundPatterns on OrderRefund {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderRefund value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderRefund() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderRefund value)  $default,){
final _that = this;
switch (_that) {
case _OrderRefund():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderRefund value)?  $default,){
final _that = this;
switch (_that) {
case _OrderRefund() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderId,  int amount,  RefundReason reason,  String? note,  RefundStatus status,  DateTime createdAt,  DateTime? resolvedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderRefund() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderId,  int amount,  RefundReason reason,  String? note,  RefundStatus status,  DateTime createdAt,  DateTime? resolvedAt)  $default,) {final _that = this;
switch (_that) {
case _OrderRefund():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderId,  int amount,  RefundReason reason,  String? note,  RefundStatus status,  DateTime createdAt,  DateTime? resolvedAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderRefund() when $default != null:
return $default(_that.id,_that.orderId,_that.amount,_that.reason,_that.note,_that.status,_that.createdAt,_that.resolvedAt);case _:
  return null;

}
}

}

/// @nodoc


class _OrderRefund implements OrderRefund {
  const _OrderRefund({required this.id, required this.orderId, required this.amount, required this.reason, this.note, required this.status, required this.createdAt, this.resolvedAt});
  

@override final  String id;
@override final  String orderId;
@override final  int amount;
// centavos
@override final  RefundReason reason;
@override final  String? note;
@override final  RefundStatus status;
@override final  DateTime createdAt;
@override final  DateTime? resolvedAt;

/// Create a copy of OrderRefund
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderRefundCopyWith<_OrderRefund> get copyWith => __$OrderRefundCopyWithImpl<_OrderRefund>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderRefund&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.resolvedAt, resolvedAt) || other.resolvedAt == resolvedAt));
}


@override
int get hashCode => Object.hash(runtimeType,id,orderId,amount,reason,note,status,createdAt,resolvedAt);

@override
String toString() {
  return 'OrderRefund(id: $id, orderId: $orderId, amount: $amount, reason: $reason, note: $note, status: $status, createdAt: $createdAt, resolvedAt: $resolvedAt)';
}


}

/// @nodoc
abstract mixin class _$OrderRefundCopyWith<$Res> implements $OrderRefundCopyWith<$Res> {
  factory _$OrderRefundCopyWith(_OrderRefund value, $Res Function(_OrderRefund) _then) = __$OrderRefundCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderId, int amount, RefundReason reason, String? note, RefundStatus status, DateTime createdAt, DateTime? resolvedAt
});




}
/// @nodoc
class __$OrderRefundCopyWithImpl<$Res>
    implements _$OrderRefundCopyWith<$Res> {
  __$OrderRefundCopyWithImpl(this._self, this._then);

  final _OrderRefund _self;
  final $Res Function(_OrderRefund) _then;

/// Create a copy of OrderRefund
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? amount = null,Object? reason = null,Object? note = freezed,Object? status = null,Object? createdAt = null,Object? resolvedAt = freezed,}) {
  return _then(_OrderRefund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RefundReason,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RefundStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,resolvedAt: freezed == resolvedAt ? _self.resolvedAt : resolvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
