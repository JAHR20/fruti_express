// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manager_orders_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ManagerOrdersState {

 ManagerOrdersStatus get status; List<Order> get orders;/// Pedido sobre el que hay una acción en curso.
 String? get processingOrderId;/// Último error. Con la lista cargada se muestra como aviso.
 String? get errorMessage;
/// Create a copy of ManagerOrdersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagerOrdersStateCopyWith<ManagerOrdersState> get copyWith => _$ManagerOrdersStateCopyWithImpl<ManagerOrdersState>(this as ManagerOrdersState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagerOrdersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.processingOrderId, processingOrderId) || other.processingOrderId == processingOrderId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(orders),processingOrderId,errorMessage);

@override
String toString() {
  return 'ManagerOrdersState(status: $status, orders: $orders, processingOrderId: $processingOrderId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class $ManagerOrdersStateCopyWith<$Res>  {
  factory $ManagerOrdersStateCopyWith(ManagerOrdersState value, $Res Function(ManagerOrdersState) _then) = _$ManagerOrdersStateCopyWithImpl;
@useResult
$Res call({
 ManagerOrdersStatus status, List<Order> orders, String? processingOrderId, String? errorMessage
});




}
/// @nodoc
class _$ManagerOrdersStateCopyWithImpl<$Res>
    implements $ManagerOrdersStateCopyWith<$Res> {
  _$ManagerOrdersStateCopyWithImpl(this._self, this._then);

  final ManagerOrdersState _self;
  final $Res Function(ManagerOrdersState) _then;

/// Create a copy of ManagerOrdersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? orders = null,Object? processingOrderId = freezed,Object? errorMessage = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ManagerOrdersStatus,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,processingOrderId: freezed == processingOrderId ? _self.processingOrderId : processingOrderId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ManagerOrdersState].
extension ManagerOrdersStatePatterns on ManagerOrdersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagerOrdersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagerOrdersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagerOrdersState value)  $default,){
final _that = this;
switch (_that) {
case _ManagerOrdersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagerOrdersState value)?  $default,){
final _that = this;
switch (_that) {
case _ManagerOrdersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ManagerOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagerOrdersState() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ManagerOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ManagerOrdersState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ManagerOrdersStatus status,  List<Order> orders,  String? processingOrderId,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ManagerOrdersState() when $default != null:
return $default(_that.status,_that.orders,_that.processingOrderId,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ManagerOrdersState implements ManagerOrdersState {
  const _ManagerOrdersState({this.status = ManagerOrdersStatus.initial, final  List<Order> orders = const [], this.processingOrderId, this.errorMessage}): _orders = orders;
  

@override@JsonKey() final  ManagerOrdersStatus status;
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

/// Create a copy of ManagerOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagerOrdersStateCopyWith<_ManagerOrdersState> get copyWith => __$ManagerOrdersStateCopyWithImpl<_ManagerOrdersState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagerOrdersState&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.processingOrderId, processingOrderId) || other.processingOrderId == processingOrderId)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_orders),processingOrderId,errorMessage);

@override
String toString() {
  return 'ManagerOrdersState(status: $status, orders: $orders, processingOrderId: $processingOrderId, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ManagerOrdersStateCopyWith<$Res> implements $ManagerOrdersStateCopyWith<$Res> {
  factory _$ManagerOrdersStateCopyWith(_ManagerOrdersState value, $Res Function(_ManagerOrdersState) _then) = __$ManagerOrdersStateCopyWithImpl;
@override @useResult
$Res call({
 ManagerOrdersStatus status, List<Order> orders, String? processingOrderId, String? errorMessage
});




}
/// @nodoc
class __$ManagerOrdersStateCopyWithImpl<$Res>
    implements _$ManagerOrdersStateCopyWith<$Res> {
  __$ManagerOrdersStateCopyWithImpl(this._self, this._then);

  final _ManagerOrdersState _self;
  final $Res Function(_ManagerOrdersState) _then;

/// Create a copy of ManagerOrdersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? orders = null,Object? processingOrderId = freezed,Object? errorMessage = freezed,}) {
  return _then(_ManagerOrdersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ManagerOrdersStatus,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,processingOrderId: freezed == processingOrderId ? _self.processingOrderId : processingOrderId // ignore: cast_nullable_to_non_nullable
as String?,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
