// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'driver_orders_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DriverOrdersState {

 DriverOrdersStatus get status; List<Order> get orders;/// Pedido sobre el que hay una acción en curso.
 String? get processingOrderId;/// Último error. Con la lista cargada se muestra como aviso.
 String? get errorMessage;
/// Create a copy of DriverOrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverOrdersStateCopyWith<DriverOrdersState> get copyWith => _$DriverOrdersStateCopyWithImpl<DriverOrdersState>(this as DriverOrdersState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverOrdersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.processingOrderId, processingOrderId) || other.processingOrderId == processingOrderId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(orders),processingOrderId,errorMessage);

@override
String toString() {
  return 'DriverOrdersState(status: $status, orders: $orders, processingOrderId: $processingOrderId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $DriverOrdersStateCopyWith<$Res>  {
  factory $DriverOrdersStateCopyWith(DriverOrdersState value, $Res Function(DriverOrdersState) _then) = _$DriverOrdersStateCopyWithImpl;
@useResult
$Res call({
 DriverOrdersStatus status, List<Order> orders, String? processingOrderId, String? errorMessage
});




}
/// @nodoc
class _$DriverOrdersStateCopyWithImpl<$Res>
    implements $DriverOrdersStateCopyWith<$Res> {
  _$DriverOrdersStateCopyWithImpl(this._self, this._then);

  final DriverOrdersState _self;
  final $Res Function(DriverOrdersState) _then;

/// Create a copy of DriverOrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? orders = null,Object? processingOrderId = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DriverOrdersStatus,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,processingOrderId: freezed == processingOrderId ? _self.processingOrderId : processingOrderId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DriverOrdersState].
extension DriverOrdersStatePatterns on DriverOrdersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverOrdersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverOrdersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverOrdersState value)  $default,){
final _that = this;
switch (_that) {
case _DriverOrdersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverOrdersState value)?  $default,){
final _that = this;
switch (_that) {
case _DriverOrdersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DriverOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverOrdersState() when $default != null:
return $default(_that.status,_that.orders,_that.processingOrderId,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DriverOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _DriverOrdersState():
return $default(_that.status,_that.orders,_that.processingOrderId,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DriverOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _DriverOrdersState() when $default != null:
return $default(_that.status,_that.orders,_that.processingOrderId,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _DriverOrdersState implements DriverOrdersState {
  const _DriverOrdersState({this.status = DriverOrdersStatus.initial, final  List<Order> orders = const [], this.processingOrderId, this.errorMessage}): _orders = orders;
  

@override@JsonKey() final  DriverOrdersStatus status;
 final  List<Order> _orders;
@override@JsonKey() List<Order> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}

/// Pedido sobre el que hay una acción en curso.
@override final  String? processingOrderId;
/// Último error. Con la lista cargada se muestra como aviso.
@override final  String? errorMessage;

/// Create a copy of DriverOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverOrdersStateCopyWith<_DriverOrdersState> get copyWith => __$DriverOrdersStateCopyWithImpl<_DriverOrdersState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverOrdersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.processingOrderId, processingOrderId) || other.processingOrderId == processingOrderId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_orders),processingOrderId,errorMessage);

@override
String toString() {
  return 'DriverOrdersState(status: $status, orders: $orders, processingOrderId: $processingOrderId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$DriverOrdersStateCopyWith<$Res> implements $DriverOrdersStateCopyWith<$Res> {
  factory _$DriverOrdersStateCopyWith(_DriverOrdersState value, $Res Function(_DriverOrdersState) _then) = __$DriverOrdersStateCopyWithImpl;
@override @useResult
$Res call({
 DriverOrdersStatus status, List<Order> orders, String? processingOrderId, String? errorMessage
});




}
/// @nodoc
class __$DriverOrdersStateCopyWithImpl<$Res>
    implements _$DriverOrdersStateCopyWith<$Res> {
  __$DriverOrdersStateCopyWithImpl(this._self, this._then);

  final _DriverOrdersState _self;
  final $Res Function(_DriverOrdersState) _then;

/// Create a copy of DriverOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? orders = null,Object? processingOrderId = freezed,Object? errorMessage = freezed,}) {
  return _then(_DriverOrdersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DriverOrdersStatus,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,processingOrderId: freezed == processingOrderId ? _self.processingOrderId : processingOrderId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
