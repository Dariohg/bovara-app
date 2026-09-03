// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $GanadoTable extends Ganado with TableInfo<$GanadoTable, GanadoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GanadoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _numeroAreteMeta = const VerificationMeta(
    'numeroArete',
  );
  @override
  late final GeneratedColumn<String> numeroArete = GeneratedColumn<String>(
    'numero_arete',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 0,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexoMeta = const VerificationMeta('sexo');
  @override
  late final GeneratedColumn<String> sexo = GeneratedColumn<String>(
    'sexo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaNacimientoMeta = const VerificationMeta(
    'fechaNacimiento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaNacimiento =
      GeneratedColumn<DateTime>(
        'fecha_nacimiento',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('activo'),
  );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<DateTime> fechaRegistro =
      GeneratedColumn<DateTime>(
        'fecha_registro',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  static const VerificationMeta _imagenUrlMeta = const VerificationMeta(
    'imagenUrl',
  );
  @override
  late final GeneratedColumn<String> imagenUrl = GeneratedColumn<String>(
    'imagen_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _madreIdMeta = const VerificationMeta(
    'madreId',
  );
  @override
  late final GeneratedColumn<int> madreId = GeneratedColumn<int>(
    'madre_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _padreIdMeta = const VerificationMeta(
    'padreId',
  );
  @override
  late final GeneratedColumn<int> padreId = GeneratedColumn<int>(
    'padre_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _padreNombreMeta = const VerificationMeta(
    'padreNombre',
  );
  @override
  late final GeneratedColumn<String> padreNombre = GeneratedColumn<String>(
    'padre_nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areteBotonMeta = const VerificationMeta(
    'areteBoton',
  );
  @override
  late final GeneratedColumn<bool> areteBoton = GeneratedColumn<bool>(
    'arete_boton',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arete_boton" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _areteBanderaMeta = const VerificationMeta(
    'areteBandera',
  );
  @override
  late final GeneratedColumn<bool> areteBandera = GeneratedColumn<bool>(
    'arete_bandera',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("arete_bandera" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _razaMeta = const VerificationMeta('raza');
  @override
  late final GeneratedColumn<String> raza = GeneratedColumn<String>(
    'raza',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    numeroArete,
    nombre,
    sexo,
    tipo,
    color,
    fechaNacimiento,
    estado,
    fechaRegistro,
    imagenUrl,
    notas,
    madreId,
    padreId,
    padreNombre,
    areteBoton,
    areteBandera,
    raza,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ganado';
  @override
  VerificationContext validateIntegrity(
    Insertable<GanadoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('numero_arete')) {
      context.handle(
        _numeroAreteMeta,
        numeroArete.isAcceptableOrUnknown(
          data['numero_arete']!,
          _numeroAreteMeta,
        ),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    }
    if (data.containsKey('sexo')) {
      context.handle(
        _sexoMeta,
        sexo.isAcceptableOrUnknown(data['sexo']!, _sexoMeta),
      );
    } else if (isInserting) {
      context.missing(_sexoMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('fecha_nacimiento')) {
      context.handle(
        _fechaNacimientoMeta,
        fechaNacimiento.isAcceptableOrUnknown(
          data['fecha_nacimiento']!,
          _fechaNacimientoMeta,
        ),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    }
    if (data.containsKey('imagen_url')) {
      context.handle(
        _imagenUrlMeta,
        imagenUrl.isAcceptableOrUnknown(data['imagen_url']!, _imagenUrlMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('madre_id')) {
      context.handle(
        _madreIdMeta,
        madreId.isAcceptableOrUnknown(data['madre_id']!, _madreIdMeta),
      );
    }
    if (data.containsKey('padre_id')) {
      context.handle(
        _padreIdMeta,
        padreId.isAcceptableOrUnknown(data['padre_id']!, _padreIdMeta),
      );
    }
    if (data.containsKey('padre_nombre')) {
      context.handle(
        _padreNombreMeta,
        padreNombre.isAcceptableOrUnknown(
          data['padre_nombre']!,
          _padreNombreMeta,
        ),
      );
    }
    if (data.containsKey('arete_boton')) {
      context.handle(
        _areteBotonMeta,
        areteBoton.isAcceptableOrUnknown(data['arete_boton']!, _areteBotonMeta),
      );
    }
    if (data.containsKey('arete_bandera')) {
      context.handle(
        _areteBanderaMeta,
        areteBandera.isAcceptableOrUnknown(
          data['arete_bandera']!,
          _areteBanderaMeta,
        ),
      );
    }
    if (data.containsKey('raza')) {
      context.handle(
        _razaMeta,
        raza.isAcceptableOrUnknown(data['raza']!, _razaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GanadoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GanadoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      numeroArete: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero_arete'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      ),
      sexo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sexo'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      fechaNacimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_nacimiento'],
      ),
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_registro'],
      )!,
      imagenUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imagen_url'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      madreId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}madre_id'],
      ),
      padreId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}padre_id'],
      ),
      padreNombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}padre_nombre'],
      ),
      areteBoton: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}arete_boton'],
      )!,
      areteBandera: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}arete_bandera'],
      )!,
      raza: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raza'],
      ),
    );
  }

  @override
  $GanadoTable createAlias(String alias) {
    return $GanadoTable(attachedDatabase, alias);
  }
}

class GanadoData extends DataClass implements Insertable<GanadoData> {
  final int id;
  final String? numeroArete;
  final String? nombre;
  final String sexo;
  final String tipo;
  final String? color;
  final DateTime? fechaNacimiento;
  final String estado;
  final DateTime fechaRegistro;
  final String? imagenUrl;
  final String? notas;
  final int? madreId;
  final int? padreId;
  final String? padreNombre;
  final bool areteBoton;
  final bool areteBandera;
  final String? raza;
  const GanadoData({
    required this.id,
    this.numeroArete,
    this.nombre,
    required this.sexo,
    required this.tipo,
    this.color,
    this.fechaNacimiento,
    required this.estado,
    required this.fechaRegistro,
    this.imagenUrl,
    this.notas,
    this.madreId,
    this.padreId,
    this.padreNombre,
    required this.areteBoton,
    required this.areteBandera,
    this.raza,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || numeroArete != null) {
      map['numero_arete'] = Variable<String>(numeroArete);
    }
    if (!nullToAbsent || nombre != null) {
      map['nombre'] = Variable<String>(nombre);
    }
    map['sexo'] = Variable<String>(sexo);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || fechaNacimiento != null) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento);
    }
    map['estado'] = Variable<String>(estado);
    map['fecha_registro'] = Variable<DateTime>(fechaRegistro);
    if (!nullToAbsent || imagenUrl != null) {
      map['imagen_url'] = Variable<String>(imagenUrl);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    if (!nullToAbsent || madreId != null) {
      map['madre_id'] = Variable<int>(madreId);
    }
    if (!nullToAbsent || padreId != null) {
      map['padre_id'] = Variable<int>(padreId);
    }
    if (!nullToAbsent || padreNombre != null) {
      map['padre_nombre'] = Variable<String>(padreNombre);
    }
    map['arete_boton'] = Variable<bool>(areteBoton);
    map['arete_bandera'] = Variable<bool>(areteBandera);
    if (!nullToAbsent || raza != null) {
      map['raza'] = Variable<String>(raza);
    }
    return map;
  }

  GanadoCompanion toCompanion(bool nullToAbsent) {
    return GanadoCompanion(
      id: Value(id),
      numeroArete: numeroArete == null && nullToAbsent
          ? const Value.absent()
          : Value(numeroArete),
      nombre: nombre == null && nullToAbsent
          ? const Value.absent()
          : Value(nombre),
      sexo: Value(sexo),
      tipo: Value(tipo),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      fechaNacimiento: fechaNacimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaNacimiento),
      estado: Value(estado),
      fechaRegistro: Value(fechaRegistro),
      imagenUrl: imagenUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imagenUrl),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      madreId: madreId == null && nullToAbsent
          ? const Value.absent()
          : Value(madreId),
      padreId: padreId == null && nullToAbsent
          ? const Value.absent()
          : Value(padreId),
      padreNombre: padreNombre == null && nullToAbsent
          ? const Value.absent()
          : Value(padreNombre),
      areteBoton: Value(areteBoton),
      areteBandera: Value(areteBandera),
      raza: raza == null && nullToAbsent ? const Value.absent() : Value(raza),
    );
  }

  factory GanadoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GanadoData(
      id: serializer.fromJson<int>(json['id']),
      numeroArete: serializer.fromJson<String?>(json['numeroArete']),
      nombre: serializer.fromJson<String?>(json['nombre']),
      sexo: serializer.fromJson<String>(json['sexo']),
      tipo: serializer.fromJson<String>(json['tipo']),
      color: serializer.fromJson<String?>(json['color']),
      fechaNacimiento: serializer.fromJson<DateTime?>(json['fechaNacimiento']),
      estado: serializer.fromJson<String>(json['estado']),
      fechaRegistro: serializer.fromJson<DateTime>(json['fechaRegistro']),
      imagenUrl: serializer.fromJson<String?>(json['imagenUrl']),
      notas: serializer.fromJson<String?>(json['notas']),
      madreId: serializer.fromJson<int?>(json['madreId']),
      padreId: serializer.fromJson<int?>(json['padreId']),
      padreNombre: serializer.fromJson<String?>(json['padreNombre']),
      areteBoton: serializer.fromJson<bool>(json['areteBoton']),
      areteBandera: serializer.fromJson<bool>(json['areteBandera']),
      raza: serializer.fromJson<String?>(json['raza']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'numeroArete': serializer.toJson<String?>(numeroArete),
      'nombre': serializer.toJson<String?>(nombre),
      'sexo': serializer.toJson<String>(sexo),
      'tipo': serializer.toJson<String>(tipo),
      'color': serializer.toJson<String?>(color),
      'fechaNacimiento': serializer.toJson<DateTime?>(fechaNacimiento),
      'estado': serializer.toJson<String>(estado),
      'fechaRegistro': serializer.toJson<DateTime>(fechaRegistro),
      'imagenUrl': serializer.toJson<String?>(imagenUrl),
      'notas': serializer.toJson<String?>(notas),
      'madreId': serializer.toJson<int?>(madreId),
      'padreId': serializer.toJson<int?>(padreId),
      'padreNombre': serializer.toJson<String?>(padreNombre),
      'areteBoton': serializer.toJson<bool>(areteBoton),
      'areteBandera': serializer.toJson<bool>(areteBandera),
      'raza': serializer.toJson<String?>(raza),
    };
  }

  GanadoData copyWith({
    int? id,
    Value<String?> numeroArete = const Value.absent(),
    Value<String?> nombre = const Value.absent(),
    String? sexo,
    String? tipo,
    Value<String?> color = const Value.absent(),
    Value<DateTime?> fechaNacimiento = const Value.absent(),
    String? estado,
    DateTime? fechaRegistro,
    Value<String?> imagenUrl = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    Value<int?> madreId = const Value.absent(),
    Value<int?> padreId = const Value.absent(),
    Value<String?> padreNombre = const Value.absent(),
    bool? areteBoton,
    bool? areteBandera,
    Value<String?> raza = const Value.absent(),
  }) => GanadoData(
    id: id ?? this.id,
    numeroArete: numeroArete.present ? numeroArete.value : this.numeroArete,
    nombre: nombre.present ? nombre.value : this.nombre,
    sexo: sexo ?? this.sexo,
    tipo: tipo ?? this.tipo,
    color: color.present ? color.value : this.color,
    fechaNacimiento: fechaNacimiento.present
        ? fechaNacimiento.value
        : this.fechaNacimiento,
    estado: estado ?? this.estado,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    imagenUrl: imagenUrl.present ? imagenUrl.value : this.imagenUrl,
    notas: notas.present ? notas.value : this.notas,
    madreId: madreId.present ? madreId.value : this.madreId,
    padreId: padreId.present ? padreId.value : this.padreId,
    padreNombre: padreNombre.present ? padreNombre.value : this.padreNombre,
    areteBoton: areteBoton ?? this.areteBoton,
    areteBandera: areteBandera ?? this.areteBandera,
    raza: raza.present ? raza.value : this.raza,
  );
  GanadoData copyWithCompanion(GanadoCompanion data) {
    return GanadoData(
      id: data.id.present ? data.id.value : this.id,
      numeroArete: data.numeroArete.present
          ? data.numeroArete.value
          : this.numeroArete,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      sexo: data.sexo.present ? data.sexo.value : this.sexo,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      color: data.color.present ? data.color.value : this.color,
      fechaNacimiento: data.fechaNacimiento.present
          ? data.fechaNacimiento.value
          : this.fechaNacimiento,
      estado: data.estado.present ? data.estado.value : this.estado,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
      imagenUrl: data.imagenUrl.present ? data.imagenUrl.value : this.imagenUrl,
      notas: data.notas.present ? data.notas.value : this.notas,
      madreId: data.madreId.present ? data.madreId.value : this.madreId,
      padreId: data.padreId.present ? data.padreId.value : this.padreId,
      padreNombre: data.padreNombre.present
          ? data.padreNombre.value
          : this.padreNombre,
      areteBoton: data.areteBoton.present
          ? data.areteBoton.value
          : this.areteBoton,
      areteBandera: data.areteBandera.present
          ? data.areteBandera.value
          : this.areteBandera,
      raza: data.raza.present ? data.raza.value : this.raza,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GanadoData(')
          ..write('id: $id, ')
          ..write('numeroArete: $numeroArete, ')
          ..write('nombre: $nombre, ')
          ..write('sexo: $sexo, ')
          ..write('tipo: $tipo, ')
          ..write('color: $color, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('estado: $estado, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('imagenUrl: $imagenUrl, ')
          ..write('notas: $notas, ')
          ..write('madreId: $madreId, ')
          ..write('padreId: $padreId, ')
          ..write('padreNombre: $padreNombre, ')
          ..write('areteBoton: $areteBoton, ')
          ..write('areteBandera: $areteBandera, ')
          ..write('raza: $raza')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    numeroArete,
    nombre,
    sexo,
    tipo,
    color,
    fechaNacimiento,
    estado,
    fechaRegistro,
    imagenUrl,
    notas,
    madreId,
    padreId,
    padreNombre,
    areteBoton,
    areteBandera,
    raza,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GanadoData &&
          other.id == this.id &&
          other.numeroArete == this.numeroArete &&
          other.nombre == this.nombre &&
          other.sexo == this.sexo &&
          other.tipo == this.tipo &&
          other.color == this.color &&
          other.fechaNacimiento == this.fechaNacimiento &&
          other.estado == this.estado &&
          other.fechaRegistro == this.fechaRegistro &&
          other.imagenUrl == this.imagenUrl &&
          other.notas == this.notas &&
          other.madreId == this.madreId &&
          other.padreId == this.padreId &&
          other.padreNombre == this.padreNombre &&
          other.areteBoton == this.areteBoton &&
          other.areteBandera == this.areteBandera &&
          other.raza == this.raza);
}

class GanadoCompanion extends UpdateCompanion<GanadoData> {
  final Value<int> id;
  final Value<String?> numeroArete;
  final Value<String?> nombre;
  final Value<String> sexo;
  final Value<String> tipo;
  final Value<String?> color;
  final Value<DateTime?> fechaNacimiento;
  final Value<String> estado;
  final Value<DateTime> fechaRegistro;
  final Value<String?> imagenUrl;
  final Value<String?> notas;
  final Value<int?> madreId;
  final Value<int?> padreId;
  final Value<String?> padreNombre;
  final Value<bool> areteBoton;
  final Value<bool> areteBandera;
  final Value<String?> raza;
  const GanadoCompanion({
    this.id = const Value.absent(),
    this.numeroArete = const Value.absent(),
    this.nombre = const Value.absent(),
    this.sexo = const Value.absent(),
    this.tipo = const Value.absent(),
    this.color = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.estado = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
    this.imagenUrl = const Value.absent(),
    this.notas = const Value.absent(),
    this.madreId = const Value.absent(),
    this.padreId = const Value.absent(),
    this.padreNombre = const Value.absent(),
    this.areteBoton = const Value.absent(),
    this.areteBandera = const Value.absent(),
    this.raza = const Value.absent(),
  });
  GanadoCompanion.insert({
    this.id = const Value.absent(),
    this.numeroArete = const Value.absent(),
    this.nombre = const Value.absent(),
    required String sexo,
    required String tipo,
    this.color = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.estado = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
    this.imagenUrl = const Value.absent(),
    this.notas = const Value.absent(),
    this.madreId = const Value.absent(),
    this.padreId = const Value.absent(),
    this.padreNombre = const Value.absent(),
    this.areteBoton = const Value.absent(),
    this.areteBandera = const Value.absent(),
    this.raza = const Value.absent(),
  }) : sexo = Value(sexo),
       tipo = Value(tipo);
  static Insertable<GanadoData> custom({
    Expression<int>? id,
    Expression<String>? numeroArete,
    Expression<String>? nombre,
    Expression<String>? sexo,
    Expression<String>? tipo,
    Expression<String>? color,
    Expression<DateTime>? fechaNacimiento,
    Expression<String>? estado,
    Expression<DateTime>? fechaRegistro,
    Expression<String>? imagenUrl,
    Expression<String>? notas,
    Expression<int>? madreId,
    Expression<int>? padreId,
    Expression<String>? padreNombre,
    Expression<bool>? areteBoton,
    Expression<bool>? areteBandera,
    Expression<String>? raza,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (numeroArete != null) 'numero_arete': numeroArete,
      if (nombre != null) 'nombre': nombre,
      if (sexo != null) 'sexo': sexo,
      if (tipo != null) 'tipo': tipo,
      if (color != null) 'color': color,
      if (fechaNacimiento != null) 'fecha_nacimiento': fechaNacimiento,
      if (estado != null) 'estado': estado,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
      if (imagenUrl != null) 'imagen_url': imagenUrl,
      if (notas != null) 'notas': notas,
      if (madreId != null) 'madre_id': madreId,
      if (padreId != null) 'padre_id': padreId,
      if (padreNombre != null) 'padre_nombre': padreNombre,
      if (areteBoton != null) 'arete_boton': areteBoton,
      if (areteBandera != null) 'arete_bandera': areteBandera,
      if (raza != null) 'raza': raza,
    });
  }

  GanadoCompanion copyWith({
    Value<int>? id,
    Value<String?>? numeroArete,
    Value<String?>? nombre,
    Value<String>? sexo,
    Value<String>? tipo,
    Value<String?>? color,
    Value<DateTime?>? fechaNacimiento,
    Value<String>? estado,
    Value<DateTime>? fechaRegistro,
    Value<String?>? imagenUrl,
    Value<String?>? notas,
    Value<int?>? madreId,
    Value<int?>? padreId,
    Value<String?>? padreNombre,
    Value<bool>? areteBoton,
    Value<bool>? areteBandera,
    Value<String?>? raza,
  }) {
    return GanadoCompanion(
      id: id ?? this.id,
      numeroArete: numeroArete ?? this.numeroArete,
      nombre: nombre ?? this.nombre,
      sexo: sexo ?? this.sexo,
      tipo: tipo ?? this.tipo,
      color: color ?? this.color,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      estado: estado ?? this.estado,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      notas: notas ?? this.notas,
      madreId: madreId ?? this.madreId,
      padreId: padreId ?? this.padreId,
      padreNombre: padreNombre ?? this.padreNombre,
      areteBoton: areteBoton ?? this.areteBoton,
      areteBandera: areteBandera ?? this.areteBandera,
      raza: raza ?? this.raza,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (numeroArete.present) {
      map['numero_arete'] = Variable<String>(numeroArete.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (sexo.present) {
      map['sexo'] = Variable<String>(sexo.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (fechaNacimiento.present) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<DateTime>(fechaRegistro.value);
    }
    if (imagenUrl.present) {
      map['imagen_url'] = Variable<String>(imagenUrl.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (madreId.present) {
      map['madre_id'] = Variable<int>(madreId.value);
    }
    if (padreId.present) {
      map['padre_id'] = Variable<int>(padreId.value);
    }
    if (padreNombre.present) {
      map['padre_nombre'] = Variable<String>(padreNombre.value);
    }
    if (areteBoton.present) {
      map['arete_boton'] = Variable<bool>(areteBoton.value);
    }
    if (areteBandera.present) {
      map['arete_bandera'] = Variable<bool>(areteBandera.value);
    }
    if (raza.present) {
      map['raza'] = Variable<String>(raza.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GanadoCompanion(')
          ..write('id: $id, ')
          ..write('numeroArete: $numeroArete, ')
          ..write('nombre: $nombre, ')
          ..write('sexo: $sexo, ')
          ..write('tipo: $tipo, ')
          ..write('color: $color, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('estado: $estado, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('imagenUrl: $imagenUrl, ')
          ..write('notas: $notas, ')
          ..write('madreId: $madreId, ')
          ..write('padreId: $padreId, ')
          ..write('padreNombre: $padreNombre, ')
          ..write('areteBoton: $areteBoton, ')
          ..write('areteBandera: $areteBandera, ')
          ..write('raza: $raza')
          ..write(')'))
        .toString();
  }
}

class $GanadoFotosTable extends GanadoFotos
    with TableInfo<$GanadoFotosTable, GanadoFoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GanadoFotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaCapturaMeta = const VerificationMeta(
    'fechaCaptura',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCaptura = GeneratedColumn<DateTime>(
    'fecha_captura',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    fotoPath,
    fechaCaptura,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ganado_fotos';
  @override
  VerificationContext validateIntegrity(
    Insertable<GanadoFoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_fotoPathMeta);
    }
    if (data.containsKey('fecha_captura')) {
      context.handle(
        _fechaCapturaMeta,
        fechaCaptura.isAcceptableOrUnknown(
          data['fecha_captura']!,
          _fechaCapturaMeta,
        ),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GanadoFoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GanadoFoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      )!,
      fechaCaptura: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_captura'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      ),
    );
  }

  @override
  $GanadoFotosTable createAlias(String alias) {
    return $GanadoFotosTable(attachedDatabase, alias);
  }
}

class GanadoFoto extends DataClass implements Insertable<GanadoFoto> {
  final int id;
  final int ganadoId;
  final String fotoPath;
  final DateTime fechaCaptura;
  final String? nota;
  const GanadoFoto({
    required this.id,
    required this.ganadoId,
    required this.fotoPath,
    required this.fechaCaptura,
    this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['foto_path'] = Variable<String>(fotoPath);
    map['fecha_captura'] = Variable<DateTime>(fechaCaptura);
    if (!nullToAbsent || nota != null) {
      map['nota'] = Variable<String>(nota);
    }
    return map;
  }

  GanadoFotosCompanion toCompanion(bool nullToAbsent) {
    return GanadoFotosCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      fotoPath: Value(fotoPath),
      fechaCaptura: Value(fechaCaptura),
      nota: nota == null && nullToAbsent ? const Value.absent() : Value(nota),
    );
  }

  factory GanadoFoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GanadoFoto(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      fotoPath: serializer.fromJson<String>(json['fotoPath']),
      fechaCaptura: serializer.fromJson<DateTime>(json['fechaCaptura']),
      nota: serializer.fromJson<String?>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'fotoPath': serializer.toJson<String>(fotoPath),
      'fechaCaptura': serializer.toJson<DateTime>(fechaCaptura),
      'nota': serializer.toJson<String?>(nota),
    };
  }

  GanadoFoto copyWith({
    int? id,
    int? ganadoId,
    String? fotoPath,
    DateTime? fechaCaptura,
    Value<String?> nota = const Value.absent(),
  }) => GanadoFoto(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    fotoPath: fotoPath ?? this.fotoPath,
    fechaCaptura: fechaCaptura ?? this.fechaCaptura,
    nota: nota.present ? nota.value : this.nota,
  );
  GanadoFoto copyWithCompanion(GanadoFotosCompanion data) {
    return GanadoFoto(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      fechaCaptura: data.fechaCaptura.present
          ? data.fechaCaptura.value
          : this.fechaCaptura,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GanadoFoto(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('fechaCaptura: $fechaCaptura, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ganadoId, fotoPath, fechaCaptura, nota);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GanadoFoto &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.fotoPath == this.fotoPath &&
          other.fechaCaptura == this.fechaCaptura &&
          other.nota == this.nota);
}

class GanadoFotosCompanion extends UpdateCompanion<GanadoFoto> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<String> fotoPath;
  final Value<DateTime> fechaCaptura;
  final Value<String?> nota;
  const GanadoFotosCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.fechaCaptura = const Value.absent(),
    this.nota = const Value.absent(),
  });
  GanadoFotosCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required String fotoPath,
    this.fechaCaptura = const Value.absent(),
    this.nota = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       fotoPath = Value(fotoPath);
  static Insertable<GanadoFoto> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<String>? fotoPath,
    Expression<DateTime>? fechaCaptura,
    Expression<String>? nota,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (fechaCaptura != null) 'fecha_captura': fechaCaptura,
      if (nota != null) 'nota': nota,
    });
  }

  GanadoFotosCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<String>? fotoPath,
    Value<DateTime>? fechaCaptura,
    Value<String?>? nota,
  }) {
    return GanadoFotosCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      fotoPath: fotoPath ?? this.fotoPath,
      fechaCaptura: fechaCaptura ?? this.fechaCaptura,
      nota: nota ?? this.nota,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (fechaCaptura.present) {
      map['fecha_captura'] = Variable<DateTime>(fechaCaptura.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GanadoFotosCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('fechaCaptura: $fechaCaptura, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }
}

class $EventosSalidaTable extends EventosSalida
    with TableInfo<$EventosSalidaTable, EventosSalidaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosSalidaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tipoEventoMeta = const VerificationMeta(
    'tipoEvento',
  );
  @override
  late final GeneratedColumn<String> tipoEvento = GeneratedColumn<String>(
    'tipo_evento',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaEventoMeta = const VerificationMeta(
    'fechaEvento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaEvento = GeneratedColumn<DateTime>(
    'fecha_evento',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _observacionesMeta = const VerificationMeta(
    'observaciones',
  );
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
    'observaciones',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tipoVentaMeta = const VerificationMeta(
    'tipoVenta',
  );
  @override
  late final GeneratedColumn<String> tipoVenta = GeneratedColumn<String>(
    'tipo_venta',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precioTotalMeta = const VerificationMeta(
    'precioTotal',
  );
  @override
  late final GeneratedColumn<double> precioTotal = GeneratedColumn<double>(
    'precio_total',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesoFinalMeta = const VerificationMeta(
    'pesoFinal',
  );
  @override
  late final GeneratedColumn<double> pesoFinal = GeneratedColumn<double>(
    'peso_final',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precioPorKiloMeta = const VerificationMeta(
    'precioPorKilo',
  );
  @override
  late final GeneratedColumn<double> precioPorKilo = GeneratedColumn<double>(
    'precio_por_kilo',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _compradorMeta = const VerificationMeta(
    'comprador',
  );
  @override
  late final GeneratedColumn<String> comprador = GeneratedColumn<String>(
    'comprador',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _causaMuerteMeta = const VerificationMeta(
    'causaMuerte',
  );
  @override
  late final GeneratedColumn<String> causaMuerte = GeneratedColumn<String>(
    'causa_muerte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    tipoEvento,
    fechaEvento,
    observaciones,
    tipoVenta,
    precioTotal,
    pesoFinal,
    precioPorKilo,
    comprador,
    causaMuerte,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_salida';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventosSalidaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('tipo_evento')) {
      context.handle(
        _tipoEventoMeta,
        tipoEvento.isAcceptableOrUnknown(data['tipo_evento']!, _tipoEventoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoEventoMeta);
    }
    if (data.containsKey('fecha_evento')) {
      context.handle(
        _fechaEventoMeta,
        fechaEvento.isAcceptableOrUnknown(
          data['fecha_evento']!,
          _fechaEventoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaEventoMeta);
    }
    if (data.containsKey('observaciones')) {
      context.handle(
        _observacionesMeta,
        observaciones.isAcceptableOrUnknown(
          data['observaciones']!,
          _observacionesMeta,
        ),
      );
    }
    if (data.containsKey('tipo_venta')) {
      context.handle(
        _tipoVentaMeta,
        tipoVenta.isAcceptableOrUnknown(data['tipo_venta']!, _tipoVentaMeta),
      );
    }
    if (data.containsKey('precio_total')) {
      context.handle(
        _precioTotalMeta,
        precioTotal.isAcceptableOrUnknown(
          data['precio_total']!,
          _precioTotalMeta,
        ),
      );
    }
    if (data.containsKey('peso_final')) {
      context.handle(
        _pesoFinalMeta,
        pesoFinal.isAcceptableOrUnknown(data['peso_final']!, _pesoFinalMeta),
      );
    }
    if (data.containsKey('precio_por_kilo')) {
      context.handle(
        _precioPorKiloMeta,
        precioPorKilo.isAcceptableOrUnknown(
          data['precio_por_kilo']!,
          _precioPorKiloMeta,
        ),
      );
    }
    if (data.containsKey('comprador')) {
      context.handle(
        _compradorMeta,
        comprador.isAcceptableOrUnknown(data['comprador']!, _compradorMeta),
      );
    }
    if (data.containsKey('causa_muerte')) {
      context.handle(
        _causaMuerteMeta,
        causaMuerte.isAcceptableOrUnknown(
          data['causa_muerte']!,
          _causaMuerteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosSalidaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosSalidaData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      tipoEvento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_evento'],
      )!,
      fechaEvento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_evento'],
      )!,
      observaciones: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observaciones'],
      ),
      tipoVenta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_venta'],
      ),
      precioTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}precio_total'],
      ),
      pesoFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso_final'],
      ),
      precioPorKilo: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}precio_por_kilo'],
      ),
      comprador: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comprador'],
      ),
      causaMuerte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}causa_muerte'],
      ),
    );
  }

  @override
  $EventosSalidaTable createAlias(String alias) {
    return $EventosSalidaTable(attachedDatabase, alias);
  }
}

class EventosSalidaData extends DataClass
    implements Insertable<EventosSalidaData> {
  final int id;
  final int ganadoId;
  final String tipoEvento;
  final DateTime fechaEvento;
  final String? observaciones;
  final String? tipoVenta;
  final double? precioTotal;
  final double? pesoFinal;
  final double? precioPorKilo;
  final String? comprador;
  final String? causaMuerte;
  const EventosSalidaData({
    required this.id,
    required this.ganadoId,
    required this.tipoEvento,
    required this.fechaEvento,
    this.observaciones,
    this.tipoVenta,
    this.precioTotal,
    this.pesoFinal,
    this.precioPorKilo,
    this.comprador,
    this.causaMuerte,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['tipo_evento'] = Variable<String>(tipoEvento);
    map['fecha_evento'] = Variable<DateTime>(fechaEvento);
    if (!nullToAbsent || observaciones != null) {
      map['observaciones'] = Variable<String>(observaciones);
    }
    if (!nullToAbsent || tipoVenta != null) {
      map['tipo_venta'] = Variable<String>(tipoVenta);
    }
    if (!nullToAbsent || precioTotal != null) {
      map['precio_total'] = Variable<double>(precioTotal);
    }
    if (!nullToAbsent || pesoFinal != null) {
      map['peso_final'] = Variable<double>(pesoFinal);
    }
    if (!nullToAbsent || precioPorKilo != null) {
      map['precio_por_kilo'] = Variable<double>(precioPorKilo);
    }
    if (!nullToAbsent || comprador != null) {
      map['comprador'] = Variable<String>(comprador);
    }
    if (!nullToAbsent || causaMuerte != null) {
      map['causa_muerte'] = Variable<String>(causaMuerte);
    }
    return map;
  }

  EventosSalidaCompanion toCompanion(bool nullToAbsent) {
    return EventosSalidaCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      tipoEvento: Value(tipoEvento),
      fechaEvento: Value(fechaEvento),
      observaciones: observaciones == null && nullToAbsent
          ? const Value.absent()
          : Value(observaciones),
      tipoVenta: tipoVenta == null && nullToAbsent
          ? const Value.absent()
          : Value(tipoVenta),
      precioTotal: precioTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(precioTotal),
      pesoFinal: pesoFinal == null && nullToAbsent
          ? const Value.absent()
          : Value(pesoFinal),
      precioPorKilo: precioPorKilo == null && nullToAbsent
          ? const Value.absent()
          : Value(precioPorKilo),
      comprador: comprador == null && nullToAbsent
          ? const Value.absent()
          : Value(comprador),
      causaMuerte: causaMuerte == null && nullToAbsent
          ? const Value.absent()
          : Value(causaMuerte),
    );
  }

  factory EventosSalidaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventosSalidaData(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      tipoEvento: serializer.fromJson<String>(json['tipoEvento']),
      fechaEvento: serializer.fromJson<DateTime>(json['fechaEvento']),
      observaciones: serializer.fromJson<String?>(json['observaciones']),
      tipoVenta: serializer.fromJson<String?>(json['tipoVenta']),
      precioTotal: serializer.fromJson<double?>(json['precioTotal']),
      pesoFinal: serializer.fromJson<double?>(json['pesoFinal']),
      precioPorKilo: serializer.fromJson<double?>(json['precioPorKilo']),
      comprador: serializer.fromJson<String?>(json['comprador']),
      causaMuerte: serializer.fromJson<String?>(json['causaMuerte']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'tipoEvento': serializer.toJson<String>(tipoEvento),
      'fechaEvento': serializer.toJson<DateTime>(fechaEvento),
      'observaciones': serializer.toJson<String?>(observaciones),
      'tipoVenta': serializer.toJson<String?>(tipoVenta),
      'precioTotal': serializer.toJson<double?>(precioTotal),
      'pesoFinal': serializer.toJson<double?>(pesoFinal),
      'precioPorKilo': serializer.toJson<double?>(precioPorKilo),
      'comprador': serializer.toJson<String?>(comprador),
      'causaMuerte': serializer.toJson<String?>(causaMuerte),
    };
  }

  EventosSalidaData copyWith({
    int? id,
    int? ganadoId,
    String? tipoEvento,
    DateTime? fechaEvento,
    Value<String?> observaciones = const Value.absent(),
    Value<String?> tipoVenta = const Value.absent(),
    Value<double?> precioTotal = const Value.absent(),
    Value<double?> pesoFinal = const Value.absent(),
    Value<double?> precioPorKilo = const Value.absent(),
    Value<String?> comprador = const Value.absent(),
    Value<String?> causaMuerte = const Value.absent(),
  }) => EventosSalidaData(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    tipoEvento: tipoEvento ?? this.tipoEvento,
    fechaEvento: fechaEvento ?? this.fechaEvento,
    observaciones: observaciones.present
        ? observaciones.value
        : this.observaciones,
    tipoVenta: tipoVenta.present ? tipoVenta.value : this.tipoVenta,
    precioTotal: precioTotal.present ? precioTotal.value : this.precioTotal,
    pesoFinal: pesoFinal.present ? pesoFinal.value : this.pesoFinal,
    precioPorKilo: precioPorKilo.present
        ? precioPorKilo.value
        : this.precioPorKilo,
    comprador: comprador.present ? comprador.value : this.comprador,
    causaMuerte: causaMuerte.present ? causaMuerte.value : this.causaMuerte,
  );
  EventosSalidaData copyWithCompanion(EventosSalidaCompanion data) {
    return EventosSalidaData(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      tipoEvento: data.tipoEvento.present
          ? data.tipoEvento.value
          : this.tipoEvento,
      fechaEvento: data.fechaEvento.present
          ? data.fechaEvento.value
          : this.fechaEvento,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      tipoVenta: data.tipoVenta.present ? data.tipoVenta.value : this.tipoVenta,
      precioTotal: data.precioTotal.present
          ? data.precioTotal.value
          : this.precioTotal,
      pesoFinal: data.pesoFinal.present ? data.pesoFinal.value : this.pesoFinal,
      precioPorKilo: data.precioPorKilo.present
          ? data.precioPorKilo.value
          : this.precioPorKilo,
      comprador: data.comprador.present ? data.comprador.value : this.comprador,
      causaMuerte: data.causaMuerte.present
          ? data.causaMuerte.value
          : this.causaMuerte,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventosSalidaData(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('tipoEvento: $tipoEvento, ')
          ..write('fechaEvento: $fechaEvento, ')
          ..write('observaciones: $observaciones, ')
          ..write('tipoVenta: $tipoVenta, ')
          ..write('precioTotal: $precioTotal, ')
          ..write('pesoFinal: $pesoFinal, ')
          ..write('precioPorKilo: $precioPorKilo, ')
          ..write('comprador: $comprador, ')
          ..write('causaMuerte: $causaMuerte')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ganadoId,
    tipoEvento,
    fechaEvento,
    observaciones,
    tipoVenta,
    precioTotal,
    pesoFinal,
    precioPorKilo,
    comprador,
    causaMuerte,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosSalidaData &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.tipoEvento == this.tipoEvento &&
          other.fechaEvento == this.fechaEvento &&
          other.observaciones == this.observaciones &&
          other.tipoVenta == this.tipoVenta &&
          other.precioTotal == this.precioTotal &&
          other.pesoFinal == this.pesoFinal &&
          other.precioPorKilo == this.precioPorKilo &&
          other.comprador == this.comprador &&
          other.causaMuerte == this.causaMuerte);
}

class EventosSalidaCompanion extends UpdateCompanion<EventosSalidaData> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<String> tipoEvento;
  final Value<DateTime> fechaEvento;
  final Value<String?> observaciones;
  final Value<String?> tipoVenta;
  final Value<double?> precioTotal;
  final Value<double?> pesoFinal;
  final Value<double?> precioPorKilo;
  final Value<String?> comprador;
  final Value<String?> causaMuerte;
  const EventosSalidaCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.tipoEvento = const Value.absent(),
    this.fechaEvento = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.tipoVenta = const Value.absent(),
    this.precioTotal = const Value.absent(),
    this.pesoFinal = const Value.absent(),
    this.precioPorKilo = const Value.absent(),
    this.comprador = const Value.absent(),
    this.causaMuerte = const Value.absent(),
  });
  EventosSalidaCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    this.observaciones = const Value.absent(),
    this.tipoVenta = const Value.absent(),
    this.precioTotal = const Value.absent(),
    this.pesoFinal = const Value.absent(),
    this.precioPorKilo = const Value.absent(),
    this.comprador = const Value.absent(),
    this.causaMuerte = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       tipoEvento = Value(tipoEvento),
       fechaEvento = Value(fechaEvento);
  static Insertable<EventosSalidaData> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<String>? tipoEvento,
    Expression<DateTime>? fechaEvento,
    Expression<String>? observaciones,
    Expression<String>? tipoVenta,
    Expression<double>? precioTotal,
    Expression<double>? pesoFinal,
    Expression<double>? precioPorKilo,
    Expression<String>? comprador,
    Expression<String>? causaMuerte,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (tipoEvento != null) 'tipo_evento': tipoEvento,
      if (fechaEvento != null) 'fecha_evento': fechaEvento,
      if (observaciones != null) 'observaciones': observaciones,
      if (tipoVenta != null) 'tipo_venta': tipoVenta,
      if (precioTotal != null) 'precio_total': precioTotal,
      if (pesoFinal != null) 'peso_final': pesoFinal,
      if (precioPorKilo != null) 'precio_por_kilo': precioPorKilo,
      if (comprador != null) 'comprador': comprador,
      if (causaMuerte != null) 'causa_muerte': causaMuerte,
    });
  }

  EventosSalidaCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<String>? tipoEvento,
    Value<DateTime>? fechaEvento,
    Value<String?>? observaciones,
    Value<String?>? tipoVenta,
    Value<double?>? precioTotal,
    Value<double?>? pesoFinal,
    Value<double?>? precioPorKilo,
    Value<String?>? comprador,
    Value<String?>? causaMuerte,
  }) {
    return EventosSalidaCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      tipoEvento: tipoEvento ?? this.tipoEvento,
      fechaEvento: fechaEvento ?? this.fechaEvento,
      observaciones: observaciones ?? this.observaciones,
      tipoVenta: tipoVenta ?? this.tipoVenta,
      precioTotal: precioTotal ?? this.precioTotal,
      pesoFinal: pesoFinal ?? this.pesoFinal,
      precioPorKilo: precioPorKilo ?? this.precioPorKilo,
      comprador: comprador ?? this.comprador,
      causaMuerte: causaMuerte ?? this.causaMuerte,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (tipoEvento.present) {
      map['tipo_evento'] = Variable<String>(tipoEvento.value);
    }
    if (fechaEvento.present) {
      map['fecha_evento'] = Variable<DateTime>(fechaEvento.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (tipoVenta.present) {
      map['tipo_venta'] = Variable<String>(tipoVenta.value);
    }
    if (precioTotal.present) {
      map['precio_total'] = Variable<double>(precioTotal.value);
    }
    if (pesoFinal.present) {
      map['peso_final'] = Variable<double>(pesoFinal.value);
    }
    if (precioPorKilo.present) {
      map['precio_por_kilo'] = Variable<double>(precioPorKilo.value);
    }
    if (comprador.present) {
      map['comprador'] = Variable<String>(comprador.value);
    }
    if (causaMuerte.present) {
      map['causa_muerte'] = Variable<String>(causaMuerte.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosSalidaCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('tipoEvento: $tipoEvento, ')
          ..write('fechaEvento: $fechaEvento, ')
          ..write('observaciones: $observaciones, ')
          ..write('tipoVenta: $tipoVenta, ')
          ..write('precioTotal: $precioTotal, ')
          ..write('pesoFinal: $pesoFinal, ')
          ..write('precioPorKilo: $precioPorKilo, ')
          ..write('comprador: $comprador, ')
          ..write('causaMuerte: $causaMuerte')
          ..write(')'))
        .toString();
  }
}

class $PesajesTable extends Pesajes with TableInfo<$PesajesTable, Pesaje> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PesajesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pesoMeta = const VerificationMeta('peso');
  @override
  late final GeneratedColumn<double> peso = GeneratedColumn<double>(
    'peso',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, ganadoId, fecha, peso, notas];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pesajes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pesaje> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('peso')) {
      context.handle(
        _pesoMeta,
        peso.isAcceptableOrUnknown(data['peso']!, _pesoMeta),
      );
    } else if (isInserting) {
      context.missing(_pesoMeta);
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pesaje map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pesaje(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      peso: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}peso'],
      )!,
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
    );
  }

  @override
  $PesajesTable createAlias(String alias) {
    return $PesajesTable(attachedDatabase, alias);
  }
}

class Pesaje extends DataClass implements Insertable<Pesaje> {
  final int id;
  final int ganadoId;
  final DateTime fecha;
  final double peso;
  final String? notas;
  const Pesaje({
    required this.id,
    required this.ganadoId,
    required this.fecha,
    required this.peso,
    this.notas,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['fecha'] = Variable<DateTime>(fecha);
    map['peso'] = Variable<double>(peso);
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    return map;
  }

  PesajesCompanion toCompanion(bool nullToAbsent) {
    return PesajesCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      fecha: Value(fecha),
      peso: Value(peso),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
    );
  }

  factory Pesaje.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pesaje(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      peso: serializer.fromJson<double>(json['peso']),
      notas: serializer.fromJson<String?>(json['notas']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'peso': serializer.toJson<double>(peso),
      'notas': serializer.toJson<String?>(notas),
    };
  }

  Pesaje copyWith({
    int? id,
    int? ganadoId,
    DateTime? fecha,
    double? peso,
    Value<String?> notas = const Value.absent(),
  }) => Pesaje(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    fecha: fecha ?? this.fecha,
    peso: peso ?? this.peso,
    notas: notas.present ? notas.value : this.notas,
  );
  Pesaje copyWithCompanion(PesajesCompanion data) {
    return Pesaje(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      peso: data.peso.present ? data.peso.value : this.peso,
      notas: data.notas.present ? data.notas.value : this.notas,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pesaje(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fecha: $fecha, ')
          ..write('peso: $peso, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ganadoId, fecha, peso, notas);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pesaje &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.fecha == this.fecha &&
          other.peso == this.peso &&
          other.notas == this.notas);
}

class PesajesCompanion extends UpdateCompanion<Pesaje> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<DateTime> fecha;
  final Value<double> peso;
  final Value<String?> notas;
  const PesajesCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.peso = const Value.absent(),
    this.notas = const Value.absent(),
  });
  PesajesCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required DateTime fecha,
    required double peso,
    this.notas = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       fecha = Value(fecha),
       peso = Value(peso);
  static Insertable<Pesaje> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<DateTime>? fecha,
    Expression<double>? peso,
    Expression<String>? notas,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (fecha != null) 'fecha': fecha,
      if (peso != null) 'peso': peso,
      if (notas != null) 'notas': notas,
    });
  }

  PesajesCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<DateTime>? fecha,
    Value<double>? peso,
    Value<String?>? notas,
  }) {
    return PesajesCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      fecha: fecha ?? this.fecha,
      peso: peso ?? this.peso,
      notas: notas ?? this.notas,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (peso.present) {
      map['peso'] = Variable<double>(peso.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PesajesCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fecha: $fecha, ')
          ..write('peso: $peso, ')
          ..write('notas: $notas')
          ..write(')'))
        .toString();
  }
}

class $MedicamentosTable extends Medicamentos
    with TableInfo<$MedicamentosTable, Medicamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicamentosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _imagenUrlMeta = const VerificationMeta(
    'imagenUrl',
  );
  @override
  late final GeneratedColumn<String> imagenUrl = GeneratedColumn<String>(
    'imagen_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<DateTime> fechaRegistro =
      GeneratedColumn<DateTime>(
        'fecha_registro',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    descripcion,
    imagenUrl,
    fechaRegistro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicamentos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medicamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    }
    if (data.containsKey('imagen_url')) {
      context.handle(
        _imagenUrlMeta,
        imagenUrl.isAcceptableOrUnknown(data['imagen_url']!, _imagenUrlMeta),
      );
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      ),
      imagenUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}imagen_url'],
      ),
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_registro'],
      )!,
    );
  }

  @override
  $MedicamentosTable createAlias(String alias) {
    return $MedicamentosTable(attachedDatabase, alias);
  }
}

class Medicamento extends DataClass implements Insertable<Medicamento> {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? imagenUrl;
  final DateTime fechaRegistro;
  const Medicamento({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.imagenUrl,
    required this.fechaRegistro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || descripcion != null) {
      map['descripcion'] = Variable<String>(descripcion);
    }
    if (!nullToAbsent || imagenUrl != null) {
      map['imagen_url'] = Variable<String>(imagenUrl);
    }
    map['fecha_registro'] = Variable<DateTime>(fechaRegistro);
    return map;
  }

  MedicamentosCompanion toCompanion(bool nullToAbsent) {
    return MedicamentosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      descripcion: descripcion == null && nullToAbsent
          ? const Value.absent()
          : Value(descripcion),
      imagenUrl: imagenUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imagenUrl),
      fechaRegistro: Value(fechaRegistro),
    );
  }

  factory Medicamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicamento(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      descripcion: serializer.fromJson<String?>(json['descripcion']),
      imagenUrl: serializer.fromJson<String?>(json['imagenUrl']),
      fechaRegistro: serializer.fromJson<DateTime>(json['fechaRegistro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'descripcion': serializer.toJson<String?>(descripcion),
      'imagenUrl': serializer.toJson<String?>(imagenUrl),
      'fechaRegistro': serializer.toJson<DateTime>(fechaRegistro),
    };
  }

  Medicamento copyWith({
    int? id,
    String? nombre,
    Value<String?> descripcion = const Value.absent(),
    Value<String?> imagenUrl = const Value.absent(),
    DateTime? fechaRegistro,
  }) => Medicamento(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    descripcion: descripcion.present ? descripcion.value : this.descripcion,
    imagenUrl: imagenUrl.present ? imagenUrl.value : this.imagenUrl,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
  );
  Medicamento copyWithCompanion(MedicamentosCompanion data) {
    return Medicamento(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      imagenUrl: data.imagenUrl.present ? data.imagenUrl.value : this.imagenUrl,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicamento(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('descripcion: $descripcion, ')
          ..write('imagenUrl: $imagenUrl, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nombre, descripcion, imagenUrl, fechaRegistro);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicamento &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.descripcion == this.descripcion &&
          other.imagenUrl == this.imagenUrl &&
          other.fechaRegistro == this.fechaRegistro);
}

class MedicamentosCompanion extends UpdateCompanion<Medicamento> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String?> descripcion;
  final Value<String?> imagenUrl;
  final Value<DateTime> fechaRegistro;
  const MedicamentosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.imagenUrl = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  });
  MedicamentosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.descripcion = const Value.absent(),
    this.imagenUrl = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Medicamento> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? descripcion,
    Expression<String>? imagenUrl,
    Expression<DateTime>? fechaRegistro,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (descripcion != null) 'descripcion': descripcion,
      if (imagenUrl != null) 'imagen_url': imagenUrl,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
    });
  }

  MedicamentosCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String?>? descripcion,
    Value<String?>? imagenUrl,
    Value<DateTime>? fechaRegistro,
  }) {
    return MedicamentosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      imagenUrl: imagenUrl ?? this.imagenUrl,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (imagenUrl.present) {
      map['imagen_url'] = Variable<String>(imagenUrl.value);
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<DateTime>(fechaRegistro.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicamentosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('descripcion: $descripcion, ')
          ..write('imagenUrl: $imagenUrl, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }
}

class $EventosSanitariosTable extends EventosSanitarios
    with TableInfo<$EventosSanitariosTable, EventosSanitario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosSanitariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _medicamentoIdMeta = const VerificationMeta(
    'medicamentoId',
  );
  @override
  late final GeneratedColumn<int> medicamentoId = GeneratedColumn<int>(
    'medicamento_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES medicamentos (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productoMeta = const VerificationMeta(
    'producto',
  );
  @override
  late final GeneratedColumn<String> producto = GeneratedColumn<String>(
    'producto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dosisMeta = const VerificationMeta('dosis');
  @override
  late final GeneratedColumn<String> dosis = GeneratedColumn<String>(
    'dosis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _observacionesMeta = const VerificationMeta(
    'observaciones',
  );
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
    'observaciones',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proximaDosisMeta = const VerificationMeta(
    'proximaDosis',
  );
  @override
  late final GeneratedColumn<DateTime> proximaDosis = GeneratedColumn<DateTime>(
    'proxima_dosis',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _esLoteMeta = const VerificationMeta('esLote');
  @override
  late final GeneratedColumn<bool> esLote = GeneratedColumn<bool>(
    'es_lote',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_lote" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<String> loteId = GeneratedColumn<String>(
    'lote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    medicamentoId,
    fecha,
    tipo,
    producto,
    dosis,
    observaciones,
    proximaDosis,
    esLote,
    loteId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_sanitarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventosSanitario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('medicamento_id')) {
      context.handle(
        _medicamentoIdMeta,
        medicamentoId.isAcceptableOrUnknown(
          data['medicamento_id']!,
          _medicamentoIdMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('producto')) {
      context.handle(
        _productoMeta,
        producto.isAcceptableOrUnknown(data['producto']!, _productoMeta),
      );
    } else if (isInserting) {
      context.missing(_productoMeta);
    }
    if (data.containsKey('dosis')) {
      context.handle(
        _dosisMeta,
        dosis.isAcceptableOrUnknown(data['dosis']!, _dosisMeta),
      );
    }
    if (data.containsKey('observaciones')) {
      context.handle(
        _observacionesMeta,
        observaciones.isAcceptableOrUnknown(
          data['observaciones']!,
          _observacionesMeta,
        ),
      );
    }
    if (data.containsKey('proxima_dosis')) {
      context.handle(
        _proximaDosisMeta,
        proximaDosis.isAcceptableOrUnknown(
          data['proxima_dosis']!,
          _proximaDosisMeta,
        ),
      );
    }
    if (data.containsKey('es_lote')) {
      context.handle(
        _esLoteMeta,
        esLote.isAcceptableOrUnknown(data['es_lote']!, _esLoteMeta),
      );
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosSanitario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosSanitario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      medicamentoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}medicamento_id'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      producto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}producto'],
      )!,
      dosis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dosis'],
      ),
      observaciones: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observaciones'],
      ),
      proximaDosis: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proxima_dosis'],
      ),
      esLote: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_lote'],
      )!,
      loteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_id'],
      ),
    );
  }

  @override
  $EventosSanitariosTable createAlias(String alias) {
    return $EventosSanitariosTable(attachedDatabase, alias);
  }
}

class EventosSanitario extends DataClass
    implements Insertable<EventosSanitario> {
  final int id;
  final int ganadoId;
  final int? medicamentoId;
  final DateTime fecha;
  final String tipo;
  final String producto;
  final String? dosis;
  final String? observaciones;
  final DateTime? proximaDosis;
  final bool esLote;
  final String? loteId;
  const EventosSanitario({
    required this.id,
    required this.ganadoId,
    this.medicamentoId,
    required this.fecha,
    required this.tipo,
    required this.producto,
    this.dosis,
    this.observaciones,
    this.proximaDosis,
    required this.esLote,
    this.loteId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    if (!nullToAbsent || medicamentoId != null) {
      map['medicamento_id'] = Variable<int>(medicamentoId);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    map['tipo'] = Variable<String>(tipo);
    map['producto'] = Variable<String>(producto);
    if (!nullToAbsent || dosis != null) {
      map['dosis'] = Variable<String>(dosis);
    }
    if (!nullToAbsent || observaciones != null) {
      map['observaciones'] = Variable<String>(observaciones);
    }
    if (!nullToAbsent || proximaDosis != null) {
      map['proxima_dosis'] = Variable<DateTime>(proximaDosis);
    }
    map['es_lote'] = Variable<bool>(esLote);
    if (!nullToAbsent || loteId != null) {
      map['lote_id'] = Variable<String>(loteId);
    }
    return map;
  }

  EventosSanitariosCompanion toCompanion(bool nullToAbsent) {
    return EventosSanitariosCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      medicamentoId: medicamentoId == null && nullToAbsent
          ? const Value.absent()
          : Value(medicamentoId),
      fecha: Value(fecha),
      tipo: Value(tipo),
      producto: Value(producto),
      dosis: dosis == null && nullToAbsent
          ? const Value.absent()
          : Value(dosis),
      observaciones: observaciones == null && nullToAbsent
          ? const Value.absent()
          : Value(observaciones),
      proximaDosis: proximaDosis == null && nullToAbsent
          ? const Value.absent()
          : Value(proximaDosis),
      esLote: Value(esLote),
      loteId: loteId == null && nullToAbsent
          ? const Value.absent()
          : Value(loteId),
    );
  }

  factory EventosSanitario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventosSanitario(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      medicamentoId: serializer.fromJson<int?>(json['medicamentoId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      tipo: serializer.fromJson<String>(json['tipo']),
      producto: serializer.fromJson<String>(json['producto']),
      dosis: serializer.fromJson<String?>(json['dosis']),
      observaciones: serializer.fromJson<String?>(json['observaciones']),
      proximaDosis: serializer.fromJson<DateTime?>(json['proximaDosis']),
      esLote: serializer.fromJson<bool>(json['esLote']),
      loteId: serializer.fromJson<String?>(json['loteId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'medicamentoId': serializer.toJson<int?>(medicamentoId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'tipo': serializer.toJson<String>(tipo),
      'producto': serializer.toJson<String>(producto),
      'dosis': serializer.toJson<String?>(dosis),
      'observaciones': serializer.toJson<String?>(observaciones),
      'proximaDosis': serializer.toJson<DateTime?>(proximaDosis),
      'esLote': serializer.toJson<bool>(esLote),
      'loteId': serializer.toJson<String?>(loteId),
    };
  }

  EventosSanitario copyWith({
    int? id,
    int? ganadoId,
    Value<int?> medicamentoId = const Value.absent(),
    DateTime? fecha,
    String? tipo,
    String? producto,
    Value<String?> dosis = const Value.absent(),
    Value<String?> observaciones = const Value.absent(),
    Value<DateTime?> proximaDosis = const Value.absent(),
    bool? esLote,
    Value<String?> loteId = const Value.absent(),
  }) => EventosSanitario(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    medicamentoId: medicamentoId.present
        ? medicamentoId.value
        : this.medicamentoId,
    fecha: fecha ?? this.fecha,
    tipo: tipo ?? this.tipo,
    producto: producto ?? this.producto,
    dosis: dosis.present ? dosis.value : this.dosis,
    observaciones: observaciones.present
        ? observaciones.value
        : this.observaciones,
    proximaDosis: proximaDosis.present ? proximaDosis.value : this.proximaDosis,
    esLote: esLote ?? this.esLote,
    loteId: loteId.present ? loteId.value : this.loteId,
  );
  EventosSanitario copyWithCompanion(EventosSanitariosCompanion data) {
    return EventosSanitario(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      medicamentoId: data.medicamentoId.present
          ? data.medicamentoId.value
          : this.medicamentoId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      producto: data.producto.present ? data.producto.value : this.producto,
      dosis: data.dosis.present ? data.dosis.value : this.dosis,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
      proximaDosis: data.proximaDosis.present
          ? data.proximaDosis.value
          : this.proximaDosis,
      esLote: data.esLote.present ? data.esLote.value : this.esLote,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventosSanitario(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('medicamentoId: $medicamentoId, ')
          ..write('fecha: $fecha, ')
          ..write('tipo: $tipo, ')
          ..write('producto: $producto, ')
          ..write('dosis: $dosis, ')
          ..write('observaciones: $observaciones, ')
          ..write('proximaDosis: $proximaDosis, ')
          ..write('esLote: $esLote, ')
          ..write('loteId: $loteId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ganadoId,
    medicamentoId,
    fecha,
    tipo,
    producto,
    dosis,
    observaciones,
    proximaDosis,
    esLote,
    loteId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosSanitario &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.medicamentoId == this.medicamentoId &&
          other.fecha == this.fecha &&
          other.tipo == this.tipo &&
          other.producto == this.producto &&
          other.dosis == this.dosis &&
          other.observaciones == this.observaciones &&
          other.proximaDosis == this.proximaDosis &&
          other.esLote == this.esLote &&
          other.loteId == this.loteId);
}

class EventosSanitariosCompanion extends UpdateCompanion<EventosSanitario> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<int?> medicamentoId;
  final Value<DateTime> fecha;
  final Value<String> tipo;
  final Value<String> producto;
  final Value<String?> dosis;
  final Value<String?> observaciones;
  final Value<DateTime?> proximaDosis;
  final Value<bool> esLote;
  final Value<String?> loteId;
  const EventosSanitariosCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.medicamentoId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.tipo = const Value.absent(),
    this.producto = const Value.absent(),
    this.dosis = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.proximaDosis = const Value.absent(),
    this.esLote = const Value.absent(),
    this.loteId = const Value.absent(),
  });
  EventosSanitariosCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    this.medicamentoId = const Value.absent(),
    required DateTime fecha,
    required String tipo,
    required String producto,
    this.dosis = const Value.absent(),
    this.observaciones = const Value.absent(),
    this.proximaDosis = const Value.absent(),
    this.esLote = const Value.absent(),
    this.loteId = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       fecha = Value(fecha),
       tipo = Value(tipo),
       producto = Value(producto);
  static Insertable<EventosSanitario> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<int>? medicamentoId,
    Expression<DateTime>? fecha,
    Expression<String>? tipo,
    Expression<String>? producto,
    Expression<String>? dosis,
    Expression<String>? observaciones,
    Expression<DateTime>? proximaDosis,
    Expression<bool>? esLote,
    Expression<String>? loteId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (medicamentoId != null) 'medicamento_id': medicamentoId,
      if (fecha != null) 'fecha': fecha,
      if (tipo != null) 'tipo': tipo,
      if (producto != null) 'producto': producto,
      if (dosis != null) 'dosis': dosis,
      if (observaciones != null) 'observaciones': observaciones,
      if (proximaDosis != null) 'proxima_dosis': proximaDosis,
      if (esLote != null) 'es_lote': esLote,
      if (loteId != null) 'lote_id': loteId,
    });
  }

  EventosSanitariosCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<int?>? medicamentoId,
    Value<DateTime>? fecha,
    Value<String>? tipo,
    Value<String>? producto,
    Value<String?>? dosis,
    Value<String?>? observaciones,
    Value<DateTime?>? proximaDosis,
    Value<bool>? esLote,
    Value<String?>? loteId,
  }) {
    return EventosSanitariosCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      medicamentoId: medicamentoId ?? this.medicamentoId,
      fecha: fecha ?? this.fecha,
      tipo: tipo ?? this.tipo,
      producto: producto ?? this.producto,
      dosis: dosis ?? this.dosis,
      observaciones: observaciones ?? this.observaciones,
      proximaDosis: proximaDosis ?? this.proximaDosis,
      esLote: esLote ?? this.esLote,
      loteId: loteId ?? this.loteId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (medicamentoId.present) {
      map['medicamento_id'] = Variable<int>(medicamentoId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (producto.present) {
      map['producto'] = Variable<String>(producto.value);
    }
    if (dosis.present) {
      map['dosis'] = Variable<String>(dosis.value);
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    if (proximaDosis.present) {
      map['proxima_dosis'] = Variable<DateTime>(proximaDosis.value);
    }
    if (esLote.present) {
      map['es_lote'] = Variable<bool>(esLote.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<String>(loteId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosSanitariosCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('medicamentoId: $medicamentoId, ')
          ..write('fecha: $fecha, ')
          ..write('tipo: $tipo, ')
          ..write('producto: $producto, ')
          ..write('dosis: $dosis, ')
          ..write('observaciones: $observaciones, ')
          ..write('proximaDosis: $proximaDosis, ')
          ..write('esLote: $esLote, ')
          ..write('loteId: $loteId')
          ..write(')'))
        .toString();
  }
}

class $EventosReproductivosTable extends EventosReproductivos
    with TableInfo<$EventosReproductivosTable, EventosReproductivo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosReproductivosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tipoEventoMeta = const VerificationMeta(
    'tipoEvento',
  );
  @override
  late final GeneratedColumn<String> tipoEvento = GeneratedColumn<String>(
    'tipo_evento',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaEventoMeta = const VerificationMeta(
    'fechaEvento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaEvento = GeneratedColumn<DateTime>(
    'fecha_evento',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultadoMeta = const VerificationMeta(
    'resultado',
  );
  @override
  late final GeneratedColumn<String> resultado = GeneratedColumn<String>(
    'resultado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaProbablePartoMeta =
      const VerificationMeta('fechaProbableParto');
  @override
  late final GeneratedColumn<DateTime> fechaProbableParto =
      GeneratedColumn<DateTime>(
        'fecha_probable_parto',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _observacionesMeta = const VerificationMeta(
    'observaciones',
  );
  @override
  late final GeneratedColumn<String> observaciones = GeneratedColumn<String>(
    'observaciones',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    tipoEvento,
    fechaEvento,
    resultado,
    fechaProbableParto,
    observaciones,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_reproductivos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventosReproductivo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('tipo_evento')) {
      context.handle(
        _tipoEventoMeta,
        tipoEvento.isAcceptableOrUnknown(data['tipo_evento']!, _tipoEventoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoEventoMeta);
    }
    if (data.containsKey('fecha_evento')) {
      context.handle(
        _fechaEventoMeta,
        fechaEvento.isAcceptableOrUnknown(
          data['fecha_evento']!,
          _fechaEventoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaEventoMeta);
    }
    if (data.containsKey('resultado')) {
      context.handle(
        _resultadoMeta,
        resultado.isAcceptableOrUnknown(data['resultado']!, _resultadoMeta),
      );
    }
    if (data.containsKey('fecha_probable_parto')) {
      context.handle(
        _fechaProbablePartoMeta,
        fechaProbableParto.isAcceptableOrUnknown(
          data['fecha_probable_parto']!,
          _fechaProbablePartoMeta,
        ),
      );
    }
    if (data.containsKey('observaciones')) {
      context.handle(
        _observacionesMeta,
        observaciones.isAcceptableOrUnknown(
          data['observaciones']!,
          _observacionesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventosReproductivo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventosReproductivo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      tipoEvento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo_evento'],
      )!,
      fechaEvento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_evento'],
      )!,
      resultado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resultado'],
      ),
      fechaProbableParto: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_probable_parto'],
      ),
      observaciones: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}observaciones'],
      ),
    );
  }

  @override
  $EventosReproductivosTable createAlias(String alias) {
    return $EventosReproductivosTable(attachedDatabase, alias);
  }
}

class EventosReproductivo extends DataClass
    implements Insertable<EventosReproductivo> {
  final int id;
  final int ganadoId;
  final String tipoEvento;
  final DateTime fechaEvento;
  final String? resultado;
  final DateTime? fechaProbableParto;
  final String? observaciones;
  const EventosReproductivo({
    required this.id,
    required this.ganadoId,
    required this.tipoEvento,
    required this.fechaEvento,
    this.resultado,
    this.fechaProbableParto,
    this.observaciones,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['tipo_evento'] = Variable<String>(tipoEvento);
    map['fecha_evento'] = Variable<DateTime>(fechaEvento);
    if (!nullToAbsent || resultado != null) {
      map['resultado'] = Variable<String>(resultado);
    }
    if (!nullToAbsent || fechaProbableParto != null) {
      map['fecha_probable_parto'] = Variable<DateTime>(fechaProbableParto);
    }
    if (!nullToAbsent || observaciones != null) {
      map['observaciones'] = Variable<String>(observaciones);
    }
    return map;
  }

  EventosReproductivosCompanion toCompanion(bool nullToAbsent) {
    return EventosReproductivosCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      tipoEvento: Value(tipoEvento),
      fechaEvento: Value(fechaEvento),
      resultado: resultado == null && nullToAbsent
          ? const Value.absent()
          : Value(resultado),
      fechaProbableParto: fechaProbableParto == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaProbableParto),
      observaciones: observaciones == null && nullToAbsent
          ? const Value.absent()
          : Value(observaciones),
    );
  }

  factory EventosReproductivo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventosReproductivo(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      tipoEvento: serializer.fromJson<String>(json['tipoEvento']),
      fechaEvento: serializer.fromJson<DateTime>(json['fechaEvento']),
      resultado: serializer.fromJson<String?>(json['resultado']),
      fechaProbableParto: serializer.fromJson<DateTime?>(
        json['fechaProbableParto'],
      ),
      observaciones: serializer.fromJson<String?>(json['observaciones']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'tipoEvento': serializer.toJson<String>(tipoEvento),
      'fechaEvento': serializer.toJson<DateTime>(fechaEvento),
      'resultado': serializer.toJson<String?>(resultado),
      'fechaProbableParto': serializer.toJson<DateTime?>(fechaProbableParto),
      'observaciones': serializer.toJson<String?>(observaciones),
    };
  }

  EventosReproductivo copyWith({
    int? id,
    int? ganadoId,
    String? tipoEvento,
    DateTime? fechaEvento,
    Value<String?> resultado = const Value.absent(),
    Value<DateTime?> fechaProbableParto = const Value.absent(),
    Value<String?> observaciones = const Value.absent(),
  }) => EventosReproductivo(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    tipoEvento: tipoEvento ?? this.tipoEvento,
    fechaEvento: fechaEvento ?? this.fechaEvento,
    resultado: resultado.present ? resultado.value : this.resultado,
    fechaProbableParto: fechaProbableParto.present
        ? fechaProbableParto.value
        : this.fechaProbableParto,
    observaciones: observaciones.present
        ? observaciones.value
        : this.observaciones,
  );
  EventosReproductivo copyWithCompanion(EventosReproductivosCompanion data) {
    return EventosReproductivo(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      tipoEvento: data.tipoEvento.present
          ? data.tipoEvento.value
          : this.tipoEvento,
      fechaEvento: data.fechaEvento.present
          ? data.fechaEvento.value
          : this.fechaEvento,
      resultado: data.resultado.present ? data.resultado.value : this.resultado,
      fechaProbableParto: data.fechaProbableParto.present
          ? data.fechaProbableParto.value
          : this.fechaProbableParto,
      observaciones: data.observaciones.present
          ? data.observaciones.value
          : this.observaciones,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventosReproductivo(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('tipoEvento: $tipoEvento, ')
          ..write('fechaEvento: $fechaEvento, ')
          ..write('resultado: $resultado, ')
          ..write('fechaProbableParto: $fechaProbableParto, ')
          ..write('observaciones: $observaciones')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ganadoId,
    tipoEvento,
    fechaEvento,
    resultado,
    fechaProbableParto,
    observaciones,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventosReproductivo &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.tipoEvento == this.tipoEvento &&
          other.fechaEvento == this.fechaEvento &&
          other.resultado == this.resultado &&
          other.fechaProbableParto == this.fechaProbableParto &&
          other.observaciones == this.observaciones);
}

class EventosReproductivosCompanion
    extends UpdateCompanion<EventosReproductivo> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<String> tipoEvento;
  final Value<DateTime> fechaEvento;
  final Value<String?> resultado;
  final Value<DateTime?> fechaProbableParto;
  final Value<String?> observaciones;
  const EventosReproductivosCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.tipoEvento = const Value.absent(),
    this.fechaEvento = const Value.absent(),
    this.resultado = const Value.absent(),
    this.fechaProbableParto = const Value.absent(),
    this.observaciones = const Value.absent(),
  });
  EventosReproductivosCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required String tipoEvento,
    required DateTime fechaEvento,
    this.resultado = const Value.absent(),
    this.fechaProbableParto = const Value.absent(),
    this.observaciones = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       tipoEvento = Value(tipoEvento),
       fechaEvento = Value(fechaEvento);
  static Insertable<EventosReproductivo> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<String>? tipoEvento,
    Expression<DateTime>? fechaEvento,
    Expression<String>? resultado,
    Expression<DateTime>? fechaProbableParto,
    Expression<String>? observaciones,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (tipoEvento != null) 'tipo_evento': tipoEvento,
      if (fechaEvento != null) 'fecha_evento': fechaEvento,
      if (resultado != null) 'resultado': resultado,
      if (fechaProbableParto != null)
        'fecha_probable_parto': fechaProbableParto,
      if (observaciones != null) 'observaciones': observaciones,
    });
  }

  EventosReproductivosCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<String>? tipoEvento,
    Value<DateTime>? fechaEvento,
    Value<String?>? resultado,
    Value<DateTime?>? fechaProbableParto,
    Value<String?>? observaciones,
  }) {
    return EventosReproductivosCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      tipoEvento: tipoEvento ?? this.tipoEvento,
      fechaEvento: fechaEvento ?? this.fechaEvento,
      resultado: resultado ?? this.resultado,
      fechaProbableParto: fechaProbableParto ?? this.fechaProbableParto,
      observaciones: observaciones ?? this.observaciones,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (tipoEvento.present) {
      map['tipo_evento'] = Variable<String>(tipoEvento.value);
    }
    if (fechaEvento.present) {
      map['fecha_evento'] = Variable<DateTime>(fechaEvento.value);
    }
    if (resultado.present) {
      map['resultado'] = Variable<String>(resultado.value);
    }
    if (fechaProbableParto.present) {
      map['fecha_probable_parto'] = Variable<DateTime>(
        fechaProbableParto.value,
      );
    }
    if (observaciones.present) {
      map['observaciones'] = Variable<String>(observaciones.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosReproductivosCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('tipoEvento: $tipoEvento, ')
          ..write('fechaEvento: $fechaEvento, ')
          ..write('resultado: $resultado, ')
          ..write('fechaProbableParto: $fechaProbableParto, ')
          ..write('observaciones: $observaciones')
          ..write(')'))
        .toString();
  }
}

class $LactanciasTable extends Lactancias
    with TableInfo<$LactanciasTable, Lactancia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LactanciasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fechaInicioMeta = const VerificationMeta(
    'fechaInicio',
  );
  @override
  late final GeneratedColumn<DateTime> fechaInicio = GeneratedColumn<DateTime>(
    'fecha_inicio',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaFinMeta = const VerificationMeta(
    'fechaFin',
  );
  @override
  late final GeneratedColumn<DateTime> fechaFin = GeneratedColumn<DateTime>(
    'fecha_fin',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criaIdMeta = const VerificationMeta('criaId');
  @override
  late final GeneratedColumn<int> criaId = GeneratedColumn<int>(
    'cria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _partoEventoIdMeta = const VerificationMeta(
    'partoEventoId',
  );
  @override
  late final GeneratedColumn<int> partoEventoId = GeneratedColumn<int>(
    'parto_evento_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES eventos_reproductivos (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nombreReferenciaMeta = const VerificationMeta(
    'nombreReferencia',
  );
  @override
  late final GeneratedColumn<String> nombreReferencia = GeneratedColumn<String>(
    'nombre_referencia',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('activa'),
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaCreacionMeta = const VerificationMeta(
    'fechaCreacion',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>(
        'fecha_creacion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    fechaInicio,
    fechaFin,
    criaId,
    partoEventoId,
    nombreReferencia,
    estado,
    notas,
    fechaCreacion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lactancias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lactancia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('fecha_inicio')) {
      context.handle(
        _fechaInicioMeta,
        fechaInicio.isAcceptableOrUnknown(
          data['fecha_inicio']!,
          _fechaInicioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaInicioMeta);
    }
    if (data.containsKey('fecha_fin')) {
      context.handle(
        _fechaFinMeta,
        fechaFin.isAcceptableOrUnknown(data['fecha_fin']!, _fechaFinMeta),
      );
    }
    if (data.containsKey('cria_id')) {
      context.handle(
        _criaIdMeta,
        criaId.isAcceptableOrUnknown(data['cria_id']!, _criaIdMeta),
      );
    }
    if (data.containsKey('parto_evento_id')) {
      context.handle(
        _partoEventoIdMeta,
        partoEventoId.isAcceptableOrUnknown(
          data['parto_evento_id']!,
          _partoEventoIdMeta,
        ),
      );
    }
    if (data.containsKey('nombre_referencia')) {
      context.handle(
        _nombreReferenciaMeta,
        nombreReferencia.isAcceptableOrUnknown(
          data['nombre_referencia']!,
          _nombreReferenciaMeta,
        ),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
        _fechaCreacionMeta,
        fechaCreacion.isAcceptableOrUnknown(
          data['fecha_creacion']!,
          _fechaCreacionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lactancia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lactancia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      fechaInicio: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_inicio'],
      )!,
      fechaFin: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_fin'],
      ),
      criaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cria_id'],
      ),
      partoEventoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parto_evento_id'],
      ),
      nombreReferencia: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre_referencia'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      fechaCreacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_creacion'],
      )!,
    );
  }

  @override
  $LactanciasTable createAlias(String alias) {
    return $LactanciasTable(attachedDatabase, alias);
  }
}

class Lactancia extends DataClass implements Insertable<Lactancia> {
  final int id;
  final int ganadoId;
  final DateTime fechaInicio;
  final DateTime? fechaFin;
  final int? criaId;
  final int? partoEventoId;
  final String nombreReferencia;
  final String estado;
  final String? notas;
  final DateTime fechaCreacion;
  const Lactancia({
    required this.id,
    required this.ganadoId,
    required this.fechaInicio,
    this.fechaFin,
    this.criaId,
    this.partoEventoId,
    required this.nombreReferencia,
    required this.estado,
    this.notas,
    required this.fechaCreacion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['fecha_inicio'] = Variable<DateTime>(fechaInicio);
    if (!nullToAbsent || fechaFin != null) {
      map['fecha_fin'] = Variable<DateTime>(fechaFin);
    }
    if (!nullToAbsent || criaId != null) {
      map['cria_id'] = Variable<int>(criaId);
    }
    if (!nullToAbsent || partoEventoId != null) {
      map['parto_evento_id'] = Variable<int>(partoEventoId);
    }
    map['nombre_referencia'] = Variable<String>(nombreReferencia);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    return map;
  }

  LactanciasCompanion toCompanion(bool nullToAbsent) {
    return LactanciasCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      fechaInicio: Value(fechaInicio),
      fechaFin: fechaFin == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaFin),
      criaId: criaId == null && nullToAbsent
          ? const Value.absent()
          : Value(criaId),
      partoEventoId: partoEventoId == null && nullToAbsent
          ? const Value.absent()
          : Value(partoEventoId),
      nombreReferencia: Value(nombreReferencia),
      estado: Value(estado),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      fechaCreacion: Value(fechaCreacion),
    );
  }

  factory Lactancia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lactancia(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      fechaInicio: serializer.fromJson<DateTime>(json['fechaInicio']),
      fechaFin: serializer.fromJson<DateTime?>(json['fechaFin']),
      criaId: serializer.fromJson<int?>(json['criaId']),
      partoEventoId: serializer.fromJson<int?>(json['partoEventoId']),
      nombreReferencia: serializer.fromJson<String>(json['nombreReferencia']),
      estado: serializer.fromJson<String>(json['estado']),
      notas: serializer.fromJson<String?>(json['notas']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'fechaInicio': serializer.toJson<DateTime>(fechaInicio),
      'fechaFin': serializer.toJson<DateTime?>(fechaFin),
      'criaId': serializer.toJson<int?>(criaId),
      'partoEventoId': serializer.toJson<int?>(partoEventoId),
      'nombreReferencia': serializer.toJson<String>(nombreReferencia),
      'estado': serializer.toJson<String>(estado),
      'notas': serializer.toJson<String?>(notas),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
    };
  }

  Lactancia copyWith({
    int? id,
    int? ganadoId,
    DateTime? fechaInicio,
    Value<DateTime?> fechaFin = const Value.absent(),
    Value<int?> criaId = const Value.absent(),
    Value<int?> partoEventoId = const Value.absent(),
    String? nombreReferencia,
    String? estado,
    Value<String?> notas = const Value.absent(),
    DateTime? fechaCreacion,
  }) => Lactancia(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    fechaInicio: fechaInicio ?? this.fechaInicio,
    fechaFin: fechaFin.present ? fechaFin.value : this.fechaFin,
    criaId: criaId.present ? criaId.value : this.criaId,
    partoEventoId: partoEventoId.present
        ? partoEventoId.value
        : this.partoEventoId,
    nombreReferencia: nombreReferencia ?? this.nombreReferencia,
    estado: estado ?? this.estado,
    notas: notas.present ? notas.value : this.notas,
    fechaCreacion: fechaCreacion ?? this.fechaCreacion,
  );
  Lactancia copyWithCompanion(LactanciasCompanion data) {
    return Lactancia(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      fechaInicio: data.fechaInicio.present
          ? data.fechaInicio.value
          : this.fechaInicio,
      fechaFin: data.fechaFin.present ? data.fechaFin.value : this.fechaFin,
      criaId: data.criaId.present ? data.criaId.value : this.criaId,
      partoEventoId: data.partoEventoId.present
          ? data.partoEventoId.value
          : this.partoEventoId,
      nombreReferencia: data.nombreReferencia.present
          ? data.nombreReferencia.value
          : this.nombreReferencia,
      estado: data.estado.present ? data.estado.value : this.estado,
      notas: data.notas.present ? data.notas.value : this.notas,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lactancia(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('criaId: $criaId, ')
          ..write('partoEventoId: $partoEventoId, ')
          ..write('nombreReferencia: $nombreReferencia, ')
          ..write('estado: $estado, ')
          ..write('notas: $notas, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ganadoId,
    fechaInicio,
    fechaFin,
    criaId,
    partoEventoId,
    nombreReferencia,
    estado,
    notas,
    fechaCreacion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lactancia &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.fechaInicio == this.fechaInicio &&
          other.fechaFin == this.fechaFin &&
          other.criaId == this.criaId &&
          other.partoEventoId == this.partoEventoId &&
          other.nombreReferencia == this.nombreReferencia &&
          other.estado == this.estado &&
          other.notas == this.notas &&
          other.fechaCreacion == this.fechaCreacion);
}

class LactanciasCompanion extends UpdateCompanion<Lactancia> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<DateTime> fechaInicio;
  final Value<DateTime?> fechaFin;
  final Value<int?> criaId;
  final Value<int?> partoEventoId;
  final Value<String> nombreReferencia;
  final Value<String> estado;
  final Value<String?> notas;
  final Value<DateTime> fechaCreacion;
  const LactanciasCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.fechaInicio = const Value.absent(),
    this.fechaFin = const Value.absent(),
    this.criaId = const Value.absent(),
    this.partoEventoId = const Value.absent(),
    this.nombreReferencia = const Value.absent(),
    this.estado = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  });
  LactanciasCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required DateTime fechaInicio,
    this.fechaFin = const Value.absent(),
    this.criaId = const Value.absent(),
    this.partoEventoId = const Value.absent(),
    this.nombreReferencia = const Value.absent(),
    this.estado = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       fechaInicio = Value(fechaInicio);
  static Insertable<Lactancia> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<DateTime>? fechaInicio,
    Expression<DateTime>? fechaFin,
    Expression<int>? criaId,
    Expression<int>? partoEventoId,
    Expression<String>? nombreReferencia,
    Expression<String>? estado,
    Expression<String>? notas,
    Expression<DateTime>? fechaCreacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (fechaInicio != null) 'fecha_inicio': fechaInicio,
      if (fechaFin != null) 'fecha_fin': fechaFin,
      if (criaId != null) 'cria_id': criaId,
      if (partoEventoId != null) 'parto_evento_id': partoEventoId,
      if (nombreReferencia != null) 'nombre_referencia': nombreReferencia,
      if (estado != null) 'estado': estado,
      if (notas != null) 'notas': notas,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
    });
  }

  LactanciasCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<DateTime>? fechaInicio,
    Value<DateTime?>? fechaFin,
    Value<int?>? criaId,
    Value<int?>? partoEventoId,
    Value<String>? nombreReferencia,
    Value<String>? estado,
    Value<String?>? notas,
    Value<DateTime>? fechaCreacion,
  }) {
    return LactanciasCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
      criaId: criaId ?? this.criaId,
      partoEventoId: partoEventoId ?? this.partoEventoId,
      nombreReferencia: nombreReferencia ?? this.nombreReferencia,
      estado: estado ?? this.estado,
      notas: notas ?? this.notas,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (fechaInicio.present) {
      map['fecha_inicio'] = Variable<DateTime>(fechaInicio.value);
    }
    if (fechaFin.present) {
      map['fecha_fin'] = Variable<DateTime>(fechaFin.value);
    }
    if (criaId.present) {
      map['cria_id'] = Variable<int>(criaId.value);
    }
    if (partoEventoId.present) {
      map['parto_evento_id'] = Variable<int>(partoEventoId.value);
    }
    if (nombreReferencia.present) {
      map['nombre_referencia'] = Variable<String>(nombreReferencia.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LactanciasCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('fechaInicio: $fechaInicio, ')
          ..write('fechaFin: $fechaFin, ')
          ..write('criaId: $criaId, ')
          ..write('partoEventoId: $partoEventoId, ')
          ..write('nombreReferencia: $nombreReferencia, ')
          ..write('estado: $estado, ')
          ..write('notas: $notas, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }
}

class $ProduccionLecheTable extends ProduccionLeche
    with TableInfo<$ProduccionLecheTable, ProduccionLecheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProduccionLecheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _lactanciaIdMeta = const VerificationMeta(
    'lactanciaId',
  );
  @override
  late final GeneratedColumn<int> lactanciaId = GeneratedColumn<int>(
    'lactancia_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lactancias (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _litrosMeta = const VerificationMeta('litros');
  @override
  late final GeneratedColumn<double> litros = GeneratedColumn<double>(
    'litros',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ganadoId,
    lactanciaId,
    fecha,
    litros,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'produccion_leche';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProduccionLecheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('lactancia_id')) {
      context.handle(
        _lactanciaIdMeta,
        lactanciaId.isAcceptableOrUnknown(
          data['lactancia_id']!,
          _lactanciaIdMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('litros')) {
      context.handle(
        _litrosMeta,
        litros.isAcceptableOrUnknown(data['litros']!, _litrosMeta),
      );
    } else if (isInserting) {
      context.missing(_litrosMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProduccionLecheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProduccionLecheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      lactanciaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lactancia_id'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      litros: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}litros'],
      )!,
    );
  }

  @override
  $ProduccionLecheTable createAlias(String alias) {
    return $ProduccionLecheTable(attachedDatabase, alias);
  }
}

class ProduccionLecheData extends DataClass
    implements Insertable<ProduccionLecheData> {
  final int id;
  final int ganadoId;
  final int? lactanciaId;
  final DateTime fecha;
  final double litros;
  const ProduccionLecheData({
    required this.id,
    required this.ganadoId,
    this.lactanciaId,
    required this.fecha,
    required this.litros,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    if (!nullToAbsent || lactanciaId != null) {
      map['lactancia_id'] = Variable<int>(lactanciaId);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    map['litros'] = Variable<double>(litros);
    return map;
  }

  ProduccionLecheCompanion toCompanion(bool nullToAbsent) {
    return ProduccionLecheCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      lactanciaId: lactanciaId == null && nullToAbsent
          ? const Value.absent()
          : Value(lactanciaId),
      fecha: Value(fecha),
      litros: Value(litros),
    );
  }

  factory ProduccionLecheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProduccionLecheData(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      lactanciaId: serializer.fromJson<int?>(json['lactanciaId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      litros: serializer.fromJson<double>(json['litros']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'lactanciaId': serializer.toJson<int?>(lactanciaId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'litros': serializer.toJson<double>(litros),
    };
  }

  ProduccionLecheData copyWith({
    int? id,
    int? ganadoId,
    Value<int?> lactanciaId = const Value.absent(),
    DateTime? fecha,
    double? litros,
  }) => ProduccionLecheData(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    lactanciaId: lactanciaId.present ? lactanciaId.value : this.lactanciaId,
    fecha: fecha ?? this.fecha,
    litros: litros ?? this.litros,
  );
  ProduccionLecheData copyWithCompanion(ProduccionLecheCompanion data) {
    return ProduccionLecheData(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      lactanciaId: data.lactanciaId.present
          ? data.lactanciaId.value
          : this.lactanciaId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      litros: data.litros.present ? data.litros.value : this.litros,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProduccionLecheData(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('lactanciaId: $lactanciaId, ')
          ..write('fecha: $fecha, ')
          ..write('litros: $litros')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ganadoId, lactanciaId, fecha, litros);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProduccionLecheData &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.lactanciaId == this.lactanciaId &&
          other.fecha == this.fecha &&
          other.litros == this.litros);
}

class ProduccionLecheCompanion extends UpdateCompanion<ProduccionLecheData> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<int?> lactanciaId;
  final Value<DateTime> fecha;
  final Value<double> litros;
  const ProduccionLecheCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.lactanciaId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.litros = const Value.absent(),
  });
  ProduccionLecheCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    this.lactanciaId = const Value.absent(),
    required DateTime fecha,
    required double litros,
  }) : ganadoId = Value(ganadoId),
       fecha = Value(fecha),
       litros = Value(litros);
  static Insertable<ProduccionLecheData> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<int>? lactanciaId,
    Expression<DateTime>? fecha,
    Expression<double>? litros,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (lactanciaId != null) 'lactancia_id': lactanciaId,
      if (fecha != null) 'fecha': fecha,
      if (litros != null) 'litros': litros,
    });
  }

  ProduccionLecheCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<int?>? lactanciaId,
    Value<DateTime>? fecha,
    Value<double>? litros,
  }) {
    return ProduccionLecheCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      lactanciaId: lactanciaId ?? this.lactanciaId,
      fecha: fecha ?? this.fecha,
      litros: litros ?? this.litros,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (lactanciaId.present) {
      map['lactancia_id'] = Variable<int>(lactanciaId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (litros.present) {
      map['litros'] = Variable<double>(litros.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProduccionLecheCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('lactanciaId: $lactanciaId, ')
          ..write('fecha: $fecha, ')
          ..write('litros: $litros')
          ..write(')'))
        .toString();
  }
}

class $BitacoraTable extends Bitacora
    with TableInfo<$BitacoraTable, BitacoraData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BitacoraTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contenidoMeta = const VerificationMeta(
    'contenido',
  );
  @override
  late final GeneratedColumn<String> contenido = GeneratedColumn<String>(
    'contenido',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaCreacionMeta = const VerificationMeta(
    'fechaCreacion',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>(
        'fecha_creacion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  static const VerificationMeta _ultimaEdicionMeta = const VerificationMeta(
    'ultimaEdicion',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaEdicion =
      GeneratedColumn<DateTime>(
        'ultima_edicion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titulo,
    contenido,
    fechaCreacion,
    ultimaEdicion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bitacora';
  @override
  VerificationContext validateIntegrity(
    Insertable<BitacoraData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('contenido')) {
      context.handle(
        _contenidoMeta,
        contenido.isAcceptableOrUnknown(data['contenido']!, _contenidoMeta),
      );
    } else if (isInserting) {
      context.missing(_contenidoMeta);
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
        _fechaCreacionMeta,
        fechaCreacion.isAcceptableOrUnknown(
          data['fecha_creacion']!,
          _fechaCreacionMeta,
        ),
      );
    }
    if (data.containsKey('ultima_edicion')) {
      context.handle(
        _ultimaEdicionMeta,
        ultimaEdicion.isAcceptableOrUnknown(
          data['ultima_edicion']!,
          _ultimaEdicionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BitacoraData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BitacoraData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      contenido: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contenido'],
      )!,
      fechaCreacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_creacion'],
      )!,
      ultimaEdicion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_edicion'],
      )!,
    );
  }

  @override
  $BitacoraTable createAlias(String alias) {
    return $BitacoraTable(attachedDatabase, alias);
  }
}

class BitacoraData extends DataClass implements Insertable<BitacoraData> {
  final int id;
  final String titulo;
  final String contenido;
  final DateTime fechaCreacion;
  final DateTime ultimaEdicion;
  const BitacoraData({
    required this.id,
    required this.titulo,
    required this.contenido,
    required this.fechaCreacion,
    required this.ultimaEdicion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['titulo'] = Variable<String>(titulo);
    map['contenido'] = Variable<String>(contenido);
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    map['ultima_edicion'] = Variable<DateTime>(ultimaEdicion);
    return map;
  }

  BitacoraCompanion toCompanion(bool nullToAbsent) {
    return BitacoraCompanion(
      id: Value(id),
      titulo: Value(titulo),
      contenido: Value(contenido),
      fechaCreacion: Value(fechaCreacion),
      ultimaEdicion: Value(ultimaEdicion),
    );
  }

  factory BitacoraData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BitacoraData(
      id: serializer.fromJson<int>(json['id']),
      titulo: serializer.fromJson<String>(json['titulo']),
      contenido: serializer.fromJson<String>(json['contenido']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
      ultimaEdicion: serializer.fromJson<DateTime>(json['ultimaEdicion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titulo': serializer.toJson<String>(titulo),
      'contenido': serializer.toJson<String>(contenido),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
      'ultimaEdicion': serializer.toJson<DateTime>(ultimaEdicion),
    };
  }

  BitacoraData copyWith({
    int? id,
    String? titulo,
    String? contenido,
    DateTime? fechaCreacion,
    DateTime? ultimaEdicion,
  }) => BitacoraData(
    id: id ?? this.id,
    titulo: titulo ?? this.titulo,
    contenido: contenido ?? this.contenido,
    fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    ultimaEdicion: ultimaEdicion ?? this.ultimaEdicion,
  );
  BitacoraData copyWithCompanion(BitacoraCompanion data) {
    return BitacoraData(
      id: data.id.present ? data.id.value : this.id,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      contenido: data.contenido.present ? data.contenido.value : this.contenido,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
      ultimaEdicion: data.ultimaEdicion.present
          ? data.ultimaEdicion.value
          : this.ultimaEdicion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BitacoraData(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('contenido: $contenido, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('ultimaEdicion: $ultimaEdicion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, titulo, contenido, fechaCreacion, ultimaEdicion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BitacoraData &&
          other.id == this.id &&
          other.titulo == this.titulo &&
          other.contenido == this.contenido &&
          other.fechaCreacion == this.fechaCreacion &&
          other.ultimaEdicion == this.ultimaEdicion);
}

class BitacoraCompanion extends UpdateCompanion<BitacoraData> {
  final Value<int> id;
  final Value<String> titulo;
  final Value<String> contenido;
  final Value<DateTime> fechaCreacion;
  final Value<DateTime> ultimaEdicion;
  const BitacoraCompanion({
    this.id = const Value.absent(),
    this.titulo = const Value.absent(),
    this.contenido = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
    this.ultimaEdicion = const Value.absent(),
  });
  BitacoraCompanion.insert({
    this.id = const Value.absent(),
    required String titulo,
    required String contenido,
    this.fechaCreacion = const Value.absent(),
    this.ultimaEdicion = const Value.absent(),
  }) : titulo = Value(titulo),
       contenido = Value(contenido);
  static Insertable<BitacoraData> custom({
    Expression<int>? id,
    Expression<String>? titulo,
    Expression<String>? contenido,
    Expression<DateTime>? fechaCreacion,
    Expression<DateTime>? ultimaEdicion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titulo != null) 'titulo': titulo,
      if (contenido != null) 'contenido': contenido,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
      if (ultimaEdicion != null) 'ultima_edicion': ultimaEdicion,
    });
  }

  BitacoraCompanion copyWith({
    Value<int>? id,
    Value<String>? titulo,
    Value<String>? contenido,
    Value<DateTime>? fechaCreacion,
    Value<DateTime>? ultimaEdicion,
  }) {
    return BitacoraCompanion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      contenido: contenido ?? this.contenido,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      ultimaEdicion: ultimaEdicion ?? this.ultimaEdicion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (contenido.present) {
      map['contenido'] = Variable<String>(contenido.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    if (ultimaEdicion.present) {
      map['ultima_edicion'] = Variable<DateTime>(ultimaEdicion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BitacoraCompanion(')
          ..write('id: $id, ')
          ..write('titulo: $titulo, ')
          ..write('contenido: $contenido, ')
          ..write('fechaCreacion: $fechaCreacion, ')
          ..write('ultimaEdicion: $ultimaEdicion')
          ..write(')'))
        .toString();
  }
}

class $MovimientosFinancierosTable extends MovimientosFinancieros
    with TableInfo<$MovimientosFinancierosTable, MovimientosFinanciero> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MovimientosFinancierosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoMeta = const VerificationMeta('monto');
  @override
  late final GeneratedColumn<double> monto = GeneratedColumn<double>(
    'monto',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proveedorCompradorMeta =
      const VerificationMeta('proveedorComprador');
  @override
  late final GeneratedColumn<String> proveedorComprador =
      GeneratedColumn<String>(
        'proveedor_comprador',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<DateTime> fechaRegistro =
      GeneratedColumn<DateTime>(
        'fecha_registro',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tipo,
    monto,
    fecha,
    categoria,
    ganadoId,
    descripcion,
    proveedorComprador,
    notas,
    fechaRegistro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'movimientos_financieros';
  @override
  VerificationContext validateIntegrity(
    Insertable<MovimientosFinanciero> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('monto')) {
      context.handle(
        _montoMeta,
        monto.isAcceptableOrUnknown(data['monto']!, _montoMeta),
      );
    } else if (isInserting) {
      context.missing(_montoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaMeta);
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descripcionMeta);
    }
    if (data.containsKey('proveedor_comprador')) {
      context.handle(
        _proveedorCompradorMeta,
        proveedorComprador.isAcceptableOrUnknown(
          data['proveedor_comprador']!,
          _proveedorCompradorMeta,
        ),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MovimientosFinanciero map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MovimientosFinanciero(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      monto: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}monto'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      ),
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      )!,
      proveedorComprador: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proveedor_comprador'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_registro'],
      )!,
    );
  }

  @override
  $MovimientosFinancierosTable createAlias(String alias) {
    return $MovimientosFinancierosTable(attachedDatabase, alias);
  }
}

class MovimientosFinanciero extends DataClass
    implements Insertable<MovimientosFinanciero> {
  final int id;

  /// 'ingreso' | 'gasto'
  final String tipo;
  final double monto;
  final DateTime fecha;

  /// Categoria libre: alimentacion, medicamento, mano_obra, leche,
  /// apoyo_gobierno, mantenimiento, combustible, otro, etc.
  final String categoria;
  final int? ganadoId;
  final String descripcion;
  final String? proveedorComprador;
  final String? notas;

  /// Fecha real de creacion del registro (audit trail).
  final DateTime fechaRegistro;
  const MovimientosFinanciero({
    required this.id,
    required this.tipo,
    required this.monto,
    required this.fecha,
    required this.categoria,
    this.ganadoId,
    required this.descripcion,
    this.proveedorComprador,
    this.notas,
    required this.fechaRegistro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tipo'] = Variable<String>(tipo);
    map['monto'] = Variable<double>(monto);
    map['fecha'] = Variable<DateTime>(fecha);
    map['categoria'] = Variable<String>(categoria);
    if (!nullToAbsent || ganadoId != null) {
      map['ganado_id'] = Variable<int>(ganadoId);
    }
    map['descripcion'] = Variable<String>(descripcion);
    if (!nullToAbsent || proveedorComprador != null) {
      map['proveedor_comprador'] = Variable<String>(proveedorComprador);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['fecha_registro'] = Variable<DateTime>(fechaRegistro);
    return map;
  }

  MovimientosFinancierosCompanion toCompanion(bool nullToAbsent) {
    return MovimientosFinancierosCompanion(
      id: Value(id),
      tipo: Value(tipo),
      monto: Value(monto),
      fecha: Value(fecha),
      categoria: Value(categoria),
      ganadoId: ganadoId == null && nullToAbsent
          ? const Value.absent()
          : Value(ganadoId),
      descripcion: Value(descripcion),
      proveedorComprador: proveedorComprador == null && nullToAbsent
          ? const Value.absent()
          : Value(proveedorComprador),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      fechaRegistro: Value(fechaRegistro),
    );
  }

  factory MovimientosFinanciero.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MovimientosFinanciero(
      id: serializer.fromJson<int>(json['id']),
      tipo: serializer.fromJson<String>(json['tipo']),
      monto: serializer.fromJson<double>(json['monto']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      categoria: serializer.fromJson<String>(json['categoria']),
      ganadoId: serializer.fromJson<int?>(json['ganadoId']),
      descripcion: serializer.fromJson<String>(json['descripcion']),
      proveedorComprador: serializer.fromJson<String?>(
        json['proveedorComprador'],
      ),
      notas: serializer.fromJson<String?>(json['notas']),
      fechaRegistro: serializer.fromJson<DateTime>(json['fechaRegistro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tipo': serializer.toJson<String>(tipo),
      'monto': serializer.toJson<double>(monto),
      'fecha': serializer.toJson<DateTime>(fecha),
      'categoria': serializer.toJson<String>(categoria),
      'ganadoId': serializer.toJson<int?>(ganadoId),
      'descripcion': serializer.toJson<String>(descripcion),
      'proveedorComprador': serializer.toJson<String?>(proveedorComprador),
      'notas': serializer.toJson<String?>(notas),
      'fechaRegistro': serializer.toJson<DateTime>(fechaRegistro),
    };
  }

  MovimientosFinanciero copyWith({
    int? id,
    String? tipo,
    double? monto,
    DateTime? fecha,
    String? categoria,
    Value<int?> ganadoId = const Value.absent(),
    String? descripcion,
    Value<String?> proveedorComprador = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    DateTime? fechaRegistro,
  }) => MovimientosFinanciero(
    id: id ?? this.id,
    tipo: tipo ?? this.tipo,
    monto: monto ?? this.monto,
    fecha: fecha ?? this.fecha,
    categoria: categoria ?? this.categoria,
    ganadoId: ganadoId.present ? ganadoId.value : this.ganadoId,
    descripcion: descripcion ?? this.descripcion,
    proveedorComprador: proveedorComprador.present
        ? proveedorComprador.value
        : this.proveedorComprador,
    notas: notas.present ? notas.value : this.notas,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
  );
  MovimientosFinanciero copyWithCompanion(
    MovimientosFinancierosCompanion data,
  ) {
    return MovimientosFinanciero(
      id: data.id.present ? data.id.value : this.id,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      monto: data.monto.present ? data.monto.value : this.monto,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      proveedorComprador: data.proveedorComprador.present
          ? data.proveedorComprador.value
          : this.proveedorComprador,
      notas: data.notas.present ? data.notas.value : this.notas,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosFinanciero(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('categoria: $categoria, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('descripcion: $descripcion, ')
          ..write('proveedorComprador: $proveedorComprador, ')
          ..write('notas: $notas, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tipo,
    monto,
    fecha,
    categoria,
    ganadoId,
    descripcion,
    proveedorComprador,
    notas,
    fechaRegistro,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MovimientosFinanciero &&
          other.id == this.id &&
          other.tipo == this.tipo &&
          other.monto == this.monto &&
          other.fecha == this.fecha &&
          other.categoria == this.categoria &&
          other.ganadoId == this.ganadoId &&
          other.descripcion == this.descripcion &&
          other.proveedorComprador == this.proveedorComprador &&
          other.notas == this.notas &&
          other.fechaRegistro == this.fechaRegistro);
}

class MovimientosFinancierosCompanion
    extends UpdateCompanion<MovimientosFinanciero> {
  final Value<int> id;
  final Value<String> tipo;
  final Value<double> monto;
  final Value<DateTime> fecha;
  final Value<String> categoria;
  final Value<int?> ganadoId;
  final Value<String> descripcion;
  final Value<String?> proveedorComprador;
  final Value<String?> notas;
  final Value<DateTime> fechaRegistro;
  const MovimientosFinancierosCompanion({
    this.id = const Value.absent(),
    this.tipo = const Value.absent(),
    this.monto = const Value.absent(),
    this.fecha = const Value.absent(),
    this.categoria = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.proveedorComprador = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  });
  MovimientosFinancierosCompanion.insert({
    this.id = const Value.absent(),
    required String tipo,
    required double monto,
    required DateTime fecha,
    required String categoria,
    this.ganadoId = const Value.absent(),
    required String descripcion,
    this.proveedorComprador = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
  }) : tipo = Value(tipo),
       monto = Value(monto),
       fecha = Value(fecha),
       categoria = Value(categoria),
       descripcion = Value(descripcion);
  static Insertable<MovimientosFinanciero> custom({
    Expression<int>? id,
    Expression<String>? tipo,
    Expression<double>? monto,
    Expression<DateTime>? fecha,
    Expression<String>? categoria,
    Expression<int>? ganadoId,
    Expression<String>? descripcion,
    Expression<String>? proveedorComprador,
    Expression<String>? notas,
    Expression<DateTime>? fechaRegistro,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tipo != null) 'tipo': tipo,
      if (monto != null) 'monto': monto,
      if (fecha != null) 'fecha': fecha,
      if (categoria != null) 'categoria': categoria,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (descripcion != null) 'descripcion': descripcion,
      if (proveedorComprador != null) 'proveedor_comprador': proveedorComprador,
      if (notas != null) 'notas': notas,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
    });
  }

  MovimientosFinancierosCompanion copyWith({
    Value<int>? id,
    Value<String>? tipo,
    Value<double>? monto,
    Value<DateTime>? fecha,
    Value<String>? categoria,
    Value<int?>? ganadoId,
    Value<String>? descripcion,
    Value<String?>? proveedorComprador,
    Value<String?>? notas,
    Value<DateTime>? fechaRegistro,
  }) {
    return MovimientosFinancierosCompanion(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      monto: monto ?? this.monto,
      fecha: fecha ?? this.fecha,
      categoria: categoria ?? this.categoria,
      ganadoId: ganadoId ?? this.ganadoId,
      descripcion: descripcion ?? this.descripcion,
      proveedorComprador: proveedorComprador ?? this.proveedorComprador,
      notas: notas ?? this.notas,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (monto.present) {
      map['monto'] = Variable<double>(monto.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (proveedorComprador.present) {
      map['proveedor_comprador'] = Variable<String>(proveedorComprador.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<DateTime>(fechaRegistro.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MovimientosFinancierosCompanion(')
          ..write('id: $id, ')
          ..write('tipo: $tipo, ')
          ..write('monto: $monto, ')
          ..write('fecha: $fecha, ')
          ..write('categoria: $categoria, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('descripcion: $descripcion, ')
          ..write('proveedorComprador: $proveedorComprador, ')
          ..write('notas: $notas, ')
          ..write('fechaRegistro: $fechaRegistro')
          ..write(')'))
        .toString();
  }
}

class $PotrerosTable extends Potreros with TableInfo<$PotrerosTable, Potrero> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PotrerosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('potrero'),
  );
  static const VerificationMeta _superficieMeta = const VerificationMeta(
    'superficie',
  );
  @override
  late final GeneratedColumn<double> superficie = GeneratedColumn<double>(
    'superficie',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacidadMeta = const VerificationMeta(
    'capacidad',
  );
  @override
  late final GeneratedColumn<int> capacidad = GeneratedColumn<int>(
    'capacidad',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _croquisXMeta = const VerificationMeta(
    'croquisX',
  );
  @override
  late final GeneratedColumn<double> croquisX = GeneratedColumn<double>(
    'croquis_x',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _croquisYMeta = const VerificationMeta(
    'croquisY',
  );
  @override
  late final GeneratedColumn<double> croquisY = GeneratedColumn<double>(
    'croquis_y',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _croquisWMeta = const VerificationMeta(
    'croquisW',
  );
  @override
  late final GeneratedColumn<double> croquisW = GeneratedColumn<double>(
    'croquis_w',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _croquisHMeta = const VerificationMeta(
    'croquisH',
  );
  @override
  late final GeneratedColumn<double> croquisH = GeneratedColumn<double>(
    'croquis_h',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _croquisColorMeta = const VerificationMeta(
    'croquisColor',
  );
  @override
  late final GeneratedColumn<String> croquisColor = GeneratedColumn<String>(
    'croquis_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaCreacionMeta = const VerificationMeta(
    'fechaCreacion',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>(
        'fecha_creacion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    tipo,
    superficie,
    capacidad,
    notas,
    croquisX,
    croquisY,
    croquisW,
    croquisH,
    croquisColor,
    fechaCreacion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'potreros';
  @override
  VerificationContext validateIntegrity(
    Insertable<Potrero> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    }
    if (data.containsKey('superficie')) {
      context.handle(
        _superficieMeta,
        superficie.isAcceptableOrUnknown(data['superficie']!, _superficieMeta),
      );
    }
    if (data.containsKey('capacidad')) {
      context.handle(
        _capacidadMeta,
        capacidad.isAcceptableOrUnknown(data['capacidad']!, _capacidadMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('croquis_x')) {
      context.handle(
        _croquisXMeta,
        croquisX.isAcceptableOrUnknown(data['croquis_x']!, _croquisXMeta),
      );
    }
    if (data.containsKey('croquis_y')) {
      context.handle(
        _croquisYMeta,
        croquisY.isAcceptableOrUnknown(data['croquis_y']!, _croquisYMeta),
      );
    }
    if (data.containsKey('croquis_w')) {
      context.handle(
        _croquisWMeta,
        croquisW.isAcceptableOrUnknown(data['croquis_w']!, _croquisWMeta),
      );
    }
    if (data.containsKey('croquis_h')) {
      context.handle(
        _croquisHMeta,
        croquisH.isAcceptableOrUnknown(data['croquis_h']!, _croquisHMeta),
      );
    }
    if (data.containsKey('croquis_color')) {
      context.handle(
        _croquisColorMeta,
        croquisColor.isAcceptableOrUnknown(
          data['croquis_color']!,
          _croquisColorMeta,
        ),
      );
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
        _fechaCreacionMeta,
        fechaCreacion.isAcceptableOrUnknown(
          data['fecha_creacion']!,
          _fechaCreacionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Potrero map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Potrero(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      superficie: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}superficie'],
      ),
      capacidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacidad'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      croquisX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}croquis_x'],
      ),
      croquisY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}croquis_y'],
      ),
      croquisW: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}croquis_w'],
      ),
      croquisH: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}croquis_h'],
      ),
      croquisColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}croquis_color'],
      ),
      fechaCreacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_creacion'],
      )!,
    );
  }

  @override
  $PotrerosTable createAlias(String alias) {
    return $PotrerosTable(attachedDatabase, alias);
  }
}

class Potrero extends DataClass implements Insertable<Potrero> {
  final int id;
  final String nombre;

  /// 'potrero' | 'corral' | 'establo'
  final String tipo;
  final double? superficie;
  final int? capacidad;
  final String? notas;
  final double? croquisX;
  final double? croquisY;
  final double? croquisW;
  final double? croquisH;

  /// Hex color string e.g. 'FF4CAF50'
  final String? croquisColor;
  final DateTime fechaCreacion;
  const Potrero({
    required this.id,
    required this.nombre,
    required this.tipo,
    this.superficie,
    this.capacidad,
    this.notas,
    this.croquisX,
    this.croquisY,
    this.croquisW,
    this.croquisH,
    this.croquisColor,
    required this.fechaCreacion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || superficie != null) {
      map['superficie'] = Variable<double>(superficie);
    }
    if (!nullToAbsent || capacidad != null) {
      map['capacidad'] = Variable<int>(capacidad);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    if (!nullToAbsent || croquisX != null) {
      map['croquis_x'] = Variable<double>(croquisX);
    }
    if (!nullToAbsent || croquisY != null) {
      map['croquis_y'] = Variable<double>(croquisY);
    }
    if (!nullToAbsent || croquisW != null) {
      map['croquis_w'] = Variable<double>(croquisW);
    }
    if (!nullToAbsent || croquisH != null) {
      map['croquis_h'] = Variable<double>(croquisH);
    }
    if (!nullToAbsent || croquisColor != null) {
      map['croquis_color'] = Variable<String>(croquisColor);
    }
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    return map;
  }

  PotrerosCompanion toCompanion(bool nullToAbsent) {
    return PotrerosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      tipo: Value(tipo),
      superficie: superficie == null && nullToAbsent
          ? const Value.absent()
          : Value(superficie),
      capacidad: capacidad == null && nullToAbsent
          ? const Value.absent()
          : Value(capacidad),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      croquisX: croquisX == null && nullToAbsent
          ? const Value.absent()
          : Value(croquisX),
      croquisY: croquisY == null && nullToAbsent
          ? const Value.absent()
          : Value(croquisY),
      croquisW: croquisW == null && nullToAbsent
          ? const Value.absent()
          : Value(croquisW),
      croquisH: croquisH == null && nullToAbsent
          ? const Value.absent()
          : Value(croquisH),
      croquisColor: croquisColor == null && nullToAbsent
          ? const Value.absent()
          : Value(croquisColor),
      fechaCreacion: Value(fechaCreacion),
    );
  }

  factory Potrero.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Potrero(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      superficie: serializer.fromJson<double?>(json['superficie']),
      capacidad: serializer.fromJson<int?>(json['capacidad']),
      notas: serializer.fromJson<String?>(json['notas']),
      croquisX: serializer.fromJson<double?>(json['croquisX']),
      croquisY: serializer.fromJson<double?>(json['croquisY']),
      croquisW: serializer.fromJson<double?>(json['croquisW']),
      croquisH: serializer.fromJson<double?>(json['croquisH']),
      croquisColor: serializer.fromJson<String?>(json['croquisColor']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'superficie': serializer.toJson<double?>(superficie),
      'capacidad': serializer.toJson<int?>(capacidad),
      'notas': serializer.toJson<String?>(notas),
      'croquisX': serializer.toJson<double?>(croquisX),
      'croquisY': serializer.toJson<double?>(croquisY),
      'croquisW': serializer.toJson<double?>(croquisW),
      'croquisH': serializer.toJson<double?>(croquisH),
      'croquisColor': serializer.toJson<String?>(croquisColor),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
    };
  }

  Potrero copyWith({
    int? id,
    String? nombre,
    String? tipo,
    Value<double?> superficie = const Value.absent(),
    Value<int?> capacidad = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    Value<double?> croquisX = const Value.absent(),
    Value<double?> croquisY = const Value.absent(),
    Value<double?> croquisW = const Value.absent(),
    Value<double?> croquisH = const Value.absent(),
    Value<String?> croquisColor = const Value.absent(),
    DateTime? fechaCreacion,
  }) => Potrero(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    superficie: superficie.present ? superficie.value : this.superficie,
    capacidad: capacidad.present ? capacidad.value : this.capacidad,
    notas: notas.present ? notas.value : this.notas,
    croquisX: croquisX.present ? croquisX.value : this.croquisX,
    croquisY: croquisY.present ? croquisY.value : this.croquisY,
    croquisW: croquisW.present ? croquisW.value : this.croquisW,
    croquisH: croquisH.present ? croquisH.value : this.croquisH,
    croquisColor: croquisColor.present ? croquisColor.value : this.croquisColor,
    fechaCreacion: fechaCreacion ?? this.fechaCreacion,
  );
  Potrero copyWithCompanion(PotrerosCompanion data) {
    return Potrero(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      superficie: data.superficie.present
          ? data.superficie.value
          : this.superficie,
      capacidad: data.capacidad.present ? data.capacidad.value : this.capacidad,
      notas: data.notas.present ? data.notas.value : this.notas,
      croquisX: data.croquisX.present ? data.croquisX.value : this.croquisX,
      croquisY: data.croquisY.present ? data.croquisY.value : this.croquisY,
      croquisW: data.croquisW.present ? data.croquisW.value : this.croquisW,
      croquisH: data.croquisH.present ? data.croquisH.value : this.croquisH,
      croquisColor: data.croquisColor.present
          ? data.croquisColor.value
          : this.croquisColor,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Potrero(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('superficie: $superficie, ')
          ..write('capacidad: $capacidad, ')
          ..write('notas: $notas, ')
          ..write('croquisX: $croquisX, ')
          ..write('croquisY: $croquisY, ')
          ..write('croquisW: $croquisW, ')
          ..write('croquisH: $croquisH, ')
          ..write('croquisColor: $croquisColor, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    tipo,
    superficie,
    capacidad,
    notas,
    croquisX,
    croquisY,
    croquisW,
    croquisH,
    croquisColor,
    fechaCreacion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Potrero &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.superficie == this.superficie &&
          other.capacidad == this.capacidad &&
          other.notas == this.notas &&
          other.croquisX == this.croquisX &&
          other.croquisY == this.croquisY &&
          other.croquisW == this.croquisW &&
          other.croquisH == this.croquisH &&
          other.croquisColor == this.croquisColor &&
          other.fechaCreacion == this.fechaCreacion);
}

class PotrerosCompanion extends UpdateCompanion<Potrero> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<double?> superficie;
  final Value<int?> capacidad;
  final Value<String?> notas;
  final Value<double?> croquisX;
  final Value<double?> croquisY;
  final Value<double?> croquisW;
  final Value<double?> croquisH;
  final Value<String?> croquisColor;
  final Value<DateTime> fechaCreacion;
  const PotrerosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.superficie = const Value.absent(),
    this.capacidad = const Value.absent(),
    this.notas = const Value.absent(),
    this.croquisX = const Value.absent(),
    this.croquisY = const Value.absent(),
    this.croquisW = const Value.absent(),
    this.croquisH = const Value.absent(),
    this.croquisColor = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  });
  PotrerosCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.tipo = const Value.absent(),
    this.superficie = const Value.absent(),
    this.capacidad = const Value.absent(),
    this.notas = const Value.absent(),
    this.croquisX = const Value.absent(),
    this.croquisY = const Value.absent(),
    this.croquisW = const Value.absent(),
    this.croquisH = const Value.absent(),
    this.croquisColor = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Potrero> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<double>? superficie,
    Expression<int>? capacidad,
    Expression<String>? notas,
    Expression<double>? croquisX,
    Expression<double>? croquisY,
    Expression<double>? croquisW,
    Expression<double>? croquisH,
    Expression<String>? croquisColor,
    Expression<DateTime>? fechaCreacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (superficie != null) 'superficie': superficie,
      if (capacidad != null) 'capacidad': capacidad,
      if (notas != null) 'notas': notas,
      if (croquisX != null) 'croquis_x': croquisX,
      if (croquisY != null) 'croquis_y': croquisY,
      if (croquisW != null) 'croquis_w': croquisW,
      if (croquisH != null) 'croquis_h': croquisH,
      if (croquisColor != null) 'croquis_color': croquisColor,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
    });
  }

  PotrerosCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<double?>? superficie,
    Value<int?>? capacidad,
    Value<String?>? notas,
    Value<double?>? croquisX,
    Value<double?>? croquisY,
    Value<double?>? croquisW,
    Value<double?>? croquisH,
    Value<String?>? croquisColor,
    Value<DateTime>? fechaCreacion,
  }) {
    return PotrerosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      superficie: superficie ?? this.superficie,
      capacidad: capacidad ?? this.capacidad,
      notas: notas ?? this.notas,
      croquisX: croquisX ?? this.croquisX,
      croquisY: croquisY ?? this.croquisY,
      croquisW: croquisW ?? this.croquisW,
      croquisH: croquisH ?? this.croquisH,
      croquisColor: croquisColor ?? this.croquisColor,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (superficie.present) {
      map['superficie'] = Variable<double>(superficie.value);
    }
    if (capacidad.present) {
      map['capacidad'] = Variable<int>(capacidad.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (croquisX.present) {
      map['croquis_x'] = Variable<double>(croquisX.value);
    }
    if (croquisY.present) {
      map['croquis_y'] = Variable<double>(croquisY.value);
    }
    if (croquisW.present) {
      map['croquis_w'] = Variable<double>(croquisW.value);
    }
    if (croquisH.present) {
      map['croquis_h'] = Variable<double>(croquisH.value);
    }
    if (croquisColor.present) {
      map['croquis_color'] = Variable<String>(croquisColor.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PotrerosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('superficie: $superficie, ')
          ..write('capacidad: $capacidad, ')
          ..write('notas: $notas, ')
          ..write('croquisX: $croquisX, ')
          ..write('croquisY: $croquisY, ')
          ..write('croquisW: $croquisW, ')
          ..write('croquisH: $croquisH, ')
          ..write('croquisColor: $croquisColor, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }
}

class $LotesTable extends Lotes with TableInfo<$LotesTable, Lote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _potreroIdMeta = const VerificationMeta(
    'potreroId',
  );
  @override
  late final GeneratedColumn<int> potreroId = GeneratedColumn<int>(
    'potrero_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES potreros (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _propositoMeta = const VerificationMeta(
    'proposito',
  );
  @override
  late final GeneratedColumn<String> proposito = GeneratedColumn<String>(
    'proposito',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('otro'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('FF4CAF50'),
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaCreacionMeta = const VerificationMeta(
    'fechaCreacion',
  );
  @override
  late final GeneratedColumn<DateTime> fechaCreacion =
      GeneratedColumn<DateTime>(
        'fecha_creacion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    potreroId,
    proposito,
    color,
    notas,
    fechaCreacion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('potrero_id')) {
      context.handle(
        _potreroIdMeta,
        potreroId.isAcceptableOrUnknown(data['potrero_id']!, _potreroIdMeta),
      );
    }
    if (data.containsKey('proposito')) {
      context.handle(
        _propositoMeta,
        proposito.isAcceptableOrUnknown(data['proposito']!, _propositoMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('fecha_creacion')) {
      context.handle(
        _fechaCreacionMeta,
        fechaCreacion.isAcceptableOrUnknown(
          data['fecha_creacion']!,
          _fechaCreacionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      potreroId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}potrero_id'],
      ),
      proposito: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}proposito'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      fechaCreacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_creacion'],
      )!,
    );
  }

  @override
  $LotesTable createAlias(String alias) {
    return $LotesTable(attachedDatabase, alias);
  }
}

class Lote extends DataClass implements Insertable<Lote> {
  final int id;
  final String nombre;
  final int? potreroId;

  /// 'engorda' | 'cria' | 'ordena' | 'cuarentena' | 'otro'
  final String proposito;

  /// Hex color string
  final String color;
  final String? notas;
  final DateTime fechaCreacion;
  const Lote({
    required this.id,
    required this.nombre,
    this.potreroId,
    required this.proposito,
    required this.color,
    this.notas,
    required this.fechaCreacion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || potreroId != null) {
      map['potrero_id'] = Variable<int>(potreroId);
    }
    map['proposito'] = Variable<String>(proposito);
    map['color'] = Variable<String>(color);
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['fecha_creacion'] = Variable<DateTime>(fechaCreacion);
    return map;
  }

  LotesCompanion toCompanion(bool nullToAbsent) {
    return LotesCompanion(
      id: Value(id),
      nombre: Value(nombre),
      potreroId: potreroId == null && nullToAbsent
          ? const Value.absent()
          : Value(potreroId),
      proposito: Value(proposito),
      color: Value(color),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      fechaCreacion: Value(fechaCreacion),
    );
  }

  factory Lote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lote(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      potreroId: serializer.fromJson<int?>(json['potreroId']),
      proposito: serializer.fromJson<String>(json['proposito']),
      color: serializer.fromJson<String>(json['color']),
      notas: serializer.fromJson<String?>(json['notas']),
      fechaCreacion: serializer.fromJson<DateTime>(json['fechaCreacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'potreroId': serializer.toJson<int?>(potreroId),
      'proposito': serializer.toJson<String>(proposito),
      'color': serializer.toJson<String>(color),
      'notas': serializer.toJson<String?>(notas),
      'fechaCreacion': serializer.toJson<DateTime>(fechaCreacion),
    };
  }

  Lote copyWith({
    int? id,
    String? nombre,
    Value<int?> potreroId = const Value.absent(),
    String? proposito,
    String? color,
    Value<String?> notas = const Value.absent(),
    DateTime? fechaCreacion,
  }) => Lote(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    potreroId: potreroId.present ? potreroId.value : this.potreroId,
    proposito: proposito ?? this.proposito,
    color: color ?? this.color,
    notas: notas.present ? notas.value : this.notas,
    fechaCreacion: fechaCreacion ?? this.fechaCreacion,
  );
  Lote copyWithCompanion(LotesCompanion data) {
    return Lote(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      potreroId: data.potreroId.present ? data.potreroId.value : this.potreroId,
      proposito: data.proposito.present ? data.proposito.value : this.proposito,
      color: data.color.present ? data.color.value : this.color,
      notas: data.notas.present ? data.notas.value : this.notas,
      fechaCreacion: data.fechaCreacion.present
          ? data.fechaCreacion.value
          : this.fechaCreacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lote(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('potreroId: $potreroId, ')
          ..write('proposito: $proposito, ')
          ..write('color: $color, ')
          ..write('notas: $notas, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    potreroId,
    proposito,
    color,
    notas,
    fechaCreacion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lote &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.potreroId == this.potreroId &&
          other.proposito == this.proposito &&
          other.color == this.color &&
          other.notas == this.notas &&
          other.fechaCreacion == this.fechaCreacion);
}

class LotesCompanion extends UpdateCompanion<Lote> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<int?> potreroId;
  final Value<String> proposito;
  final Value<String> color;
  final Value<String?> notas;
  final Value<DateTime> fechaCreacion;
  const LotesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.potreroId = const Value.absent(),
    this.proposito = const Value.absent(),
    this.color = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  });
  LotesCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    this.potreroId = const Value.absent(),
    this.proposito = const Value.absent(),
    this.color = const Value.absent(),
    this.notas = const Value.absent(),
    this.fechaCreacion = const Value.absent(),
  }) : nombre = Value(nombre);
  static Insertable<Lote> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<int>? potreroId,
    Expression<String>? proposito,
    Expression<String>? color,
    Expression<String>? notas,
    Expression<DateTime>? fechaCreacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (potreroId != null) 'potrero_id': potreroId,
      if (proposito != null) 'proposito': proposito,
      if (color != null) 'color': color,
      if (notas != null) 'notas': notas,
      if (fechaCreacion != null) 'fecha_creacion': fechaCreacion,
    });
  }

  LotesCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<int?>? potreroId,
    Value<String>? proposito,
    Value<String>? color,
    Value<String?>? notas,
    Value<DateTime>? fechaCreacion,
  }) {
    return LotesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      potreroId: potreroId ?? this.potreroId,
      proposito: proposito ?? this.proposito,
      color: color ?? this.color,
      notas: notas ?? this.notas,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (potreroId.present) {
      map['potrero_id'] = Variable<int>(potreroId.value);
    }
    if (proposito.present) {
      map['proposito'] = Variable<String>(proposito.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (fechaCreacion.present) {
      map['fecha_creacion'] = Variable<DateTime>(fechaCreacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('potreroId: $potreroId, ')
          ..write('proposito: $proposito, ')
          ..write('color: $color, ')
          ..write('notas: $notas, ')
          ..write('fechaCreacion: $fechaCreacion')
          ..write(')'))
        .toString();
  }
}

class $GanadoLotesTable extends GanadoLotes
    with TableInfo<$GanadoLotesTable, GanadoLote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GanadoLotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ganadoIdMeta = const VerificationMeta(
    'ganadoId',
  );
  @override
  late final GeneratedColumn<int> ganadoId = GeneratedColumn<int>(
    'ganado_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ganado (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<int> loteId = GeneratedColumn<int>(
    'lote_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lotes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fechaAsignacionMeta = const VerificationMeta(
    'fechaAsignacion',
  );
  @override
  late final GeneratedColumn<DateTime> fechaAsignacion =
      GeneratedColumn<DateTime>(
        'fecha_asignacion',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
        defaultValue: currentDateAndTime,
      );
  @override
  List<GeneratedColumn> get $columns => [id, ganadoId, loteId, fechaAsignacion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ganado_lotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<GanadoLote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ganado_id')) {
      context.handle(
        _ganadoIdMeta,
        ganadoId.isAcceptableOrUnknown(data['ganado_id']!, _ganadoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ganadoIdMeta);
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_loteIdMeta);
    }
    if (data.containsKey('fecha_asignacion')) {
      context.handle(
        _fechaAsignacionMeta,
        fechaAsignacion.isAcceptableOrUnknown(
          data['fecha_asignacion']!,
          _fechaAsignacionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GanadoLote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GanadoLote(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ganadoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ganado_id'],
      )!,
      loteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lote_id'],
      )!,
      fechaAsignacion: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_asignacion'],
      )!,
    );
  }

  @override
  $GanadoLotesTable createAlias(String alias) {
    return $GanadoLotesTable(attachedDatabase, alias);
  }
}

class GanadoLote extends DataClass implements Insertable<GanadoLote> {
  final int id;
  final int ganadoId;
  final int loteId;
  final DateTime fechaAsignacion;
  const GanadoLote({
    required this.id,
    required this.ganadoId,
    required this.loteId,
    required this.fechaAsignacion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ganado_id'] = Variable<int>(ganadoId);
    map['lote_id'] = Variable<int>(loteId);
    map['fecha_asignacion'] = Variable<DateTime>(fechaAsignacion);
    return map;
  }

  GanadoLotesCompanion toCompanion(bool nullToAbsent) {
    return GanadoLotesCompanion(
      id: Value(id),
      ganadoId: Value(ganadoId),
      loteId: Value(loteId),
      fechaAsignacion: Value(fechaAsignacion),
    );
  }

  factory GanadoLote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GanadoLote(
      id: serializer.fromJson<int>(json['id']),
      ganadoId: serializer.fromJson<int>(json['ganadoId']),
      loteId: serializer.fromJson<int>(json['loteId']),
      fechaAsignacion: serializer.fromJson<DateTime>(json['fechaAsignacion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ganadoId': serializer.toJson<int>(ganadoId),
      'loteId': serializer.toJson<int>(loteId),
      'fechaAsignacion': serializer.toJson<DateTime>(fechaAsignacion),
    };
  }

  GanadoLote copyWith({
    int? id,
    int? ganadoId,
    int? loteId,
    DateTime? fechaAsignacion,
  }) => GanadoLote(
    id: id ?? this.id,
    ganadoId: ganadoId ?? this.ganadoId,
    loteId: loteId ?? this.loteId,
    fechaAsignacion: fechaAsignacion ?? this.fechaAsignacion,
  );
  GanadoLote copyWithCompanion(GanadoLotesCompanion data) {
    return GanadoLote(
      id: data.id.present ? data.id.value : this.id,
      ganadoId: data.ganadoId.present ? data.ganadoId.value : this.ganadoId,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      fechaAsignacion: data.fechaAsignacion.present
          ? data.fechaAsignacion.value
          : this.fechaAsignacion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GanadoLote(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('loteId: $loteId, ')
          ..write('fechaAsignacion: $fechaAsignacion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ganadoId, loteId, fechaAsignacion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GanadoLote &&
          other.id == this.id &&
          other.ganadoId == this.ganadoId &&
          other.loteId == this.loteId &&
          other.fechaAsignacion == this.fechaAsignacion);
}

class GanadoLotesCompanion extends UpdateCompanion<GanadoLote> {
  final Value<int> id;
  final Value<int> ganadoId;
  final Value<int> loteId;
  final Value<DateTime> fechaAsignacion;
  const GanadoLotesCompanion({
    this.id = const Value.absent(),
    this.ganadoId = const Value.absent(),
    this.loteId = const Value.absent(),
    this.fechaAsignacion = const Value.absent(),
  });
  GanadoLotesCompanion.insert({
    this.id = const Value.absent(),
    required int ganadoId,
    required int loteId,
    this.fechaAsignacion = const Value.absent(),
  }) : ganadoId = Value(ganadoId),
       loteId = Value(loteId);
  static Insertable<GanadoLote> custom({
    Expression<int>? id,
    Expression<int>? ganadoId,
    Expression<int>? loteId,
    Expression<DateTime>? fechaAsignacion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ganadoId != null) 'ganado_id': ganadoId,
      if (loteId != null) 'lote_id': loteId,
      if (fechaAsignacion != null) 'fecha_asignacion': fechaAsignacion,
    });
  }

  GanadoLotesCompanion copyWith({
    Value<int>? id,
    Value<int>? ganadoId,
    Value<int>? loteId,
    Value<DateTime>? fechaAsignacion,
  }) {
    return GanadoLotesCompanion(
      id: id ?? this.id,
      ganadoId: ganadoId ?? this.ganadoId,
      loteId: loteId ?? this.loteId,
      fechaAsignacion: fechaAsignacion ?? this.fechaAsignacion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ganadoId.present) {
      map['ganado_id'] = Variable<int>(ganadoId.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<int>(loteId.value);
    }
    if (fechaAsignacion.present) {
      map['fecha_asignacion'] = Variable<DateTime>(fechaAsignacion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GanadoLotesCompanion(')
          ..write('id: $id, ')
          ..write('ganadoId: $ganadoId, ')
          ..write('loteId: $loteId, ')
          ..write('fechaAsignacion: $fechaAsignacion')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $GanadoTable ganado = $GanadoTable(this);
  late final $GanadoFotosTable ganadoFotos = $GanadoFotosTable(this);
  late final $EventosSalidaTable eventosSalida = $EventosSalidaTable(this);
  late final $PesajesTable pesajes = $PesajesTable(this);
  late final $MedicamentosTable medicamentos = $MedicamentosTable(this);
  late final $EventosSanitariosTable eventosSanitarios =
      $EventosSanitariosTable(this);
  late final $EventosReproductivosTable eventosReproductivos =
      $EventosReproductivosTable(this);
  late final $LactanciasTable lactancias = $LactanciasTable(this);
  late final $ProduccionLecheTable produccionLeche = $ProduccionLecheTable(
    this,
  );
  late final $BitacoraTable bitacora = $BitacoraTable(this);
  late final $MovimientosFinancierosTable movimientosFinancieros =
      $MovimientosFinancierosTable(this);
  late final $PotrerosTable potreros = $PotrerosTable(this);
  late final $LotesTable lotes = $LotesTable(this);
  late final $GanadoLotesTable ganadoLotes = $GanadoLotesTable(this);
  late final Index ganadoEstado = Index(
    'ganado_estado',
    'CREATE INDEX ganado_estado ON ganado (estado)',
  );
  late final Index ganadoTipo = Index(
    'ganado_tipo',
    'CREATE INDEX ganado_tipo ON ganado (tipo)',
  );
  late final Index ganadoNumeroArete = Index(
    'ganado_numero_arete',
    'CREATE INDEX ganado_numero_arete ON ganado (numero_arete)',
  );
  late final Index ganadoFotosGanadoId = Index(
    'ganado_fotos_ganado_id',
    'CREATE INDEX ganado_fotos_ganado_id ON ganado_fotos (ganado_id)',
  );
  late final Index eventosSalidaGanadoId = Index(
    'eventos_salida_ganado_id',
    'CREATE INDEX eventos_salida_ganado_id ON eventos_salida (ganado_id)',
  );
  late final Index pesajesGanadoId = Index(
    'pesajes_ganado_id',
    'CREATE INDEX pesajes_ganado_id ON pesajes (ganado_id)',
  );
  late final Index eventosSanitariosGanadoId = Index(
    'eventos_sanitarios_ganado_id',
    'CREATE INDEX eventos_sanitarios_ganado_id ON eventos_sanitarios (ganado_id)',
  );
  late final Index eventosSanitariosLoteId = Index(
    'eventos_sanitarios_lote_id',
    'CREATE INDEX eventos_sanitarios_lote_id ON eventos_sanitarios (lote_id)',
  );
  late final Index eventosReproductivosGanadoId = Index(
    'eventos_reproductivos_ganado_id',
    'CREATE INDEX eventos_reproductivos_ganado_id ON eventos_reproductivos (ganado_id)',
  );
  late final Index lactanciasGanadoIdIdx = Index(
    'lactancias_ganado_id_idx',
    'CREATE INDEX lactancias_ganado_id_idx ON lactancias (ganado_id)',
  );
  late final Index produccionLecheGanadoId = Index(
    'produccion_leche_ganado_id',
    'CREATE INDEX produccion_leche_ganado_id ON produccion_leche (ganado_id)',
  );
  late final Index produccionLecheLactanciaIdIdx = Index(
    'produccion_leche_lactancia_id_idx',
    'CREATE INDEX produccion_leche_lactancia_id_idx ON produccion_leche (lactancia_id)',
  );
  late final Index movimientosFinancierosFechaIdx = Index(
    'movimientos_financieros_fecha_idx',
    'CREATE INDEX movimientos_financieros_fecha_idx ON movimientos_financieros (fecha)',
  );
  late final Index movimientosFinancierosGanadoIdIdx = Index(
    'movimientos_financieros_ganado_id_idx',
    'CREATE INDEX movimientos_financieros_ganado_id_idx ON movimientos_financieros (ganado_id)',
  );
  late final Index potrerosNombreIdx = Index(
    'potreros_nombre_idx',
    'CREATE INDEX potreros_nombre_idx ON potreros (nombre)',
  );
  late final Index lotesNombreIdx = Index(
    'lotes_nombre_idx',
    'CREATE INDEX lotes_nombre_idx ON lotes (nombre)',
  );
  late final Index ganadoLotesGanadoIdIdx = Index(
    'ganado_lotes_ganado_id_idx',
    'CREATE INDEX ganado_lotes_ganado_id_idx ON ganado_lotes (ganado_id)',
  );
  late final Index ganadoLotesLoteIdIdx = Index(
    'ganado_lotes_lote_id_idx',
    'CREATE INDEX ganado_lotes_lote_id_idx ON ganado_lotes (lote_id)',
  );
  late final GanadoDao ganadoDao = GanadoDao(this as AppDatabase);
  late final SaludDao saludDao = SaludDao(this as AppDatabase);
  late final ReproduccionDao reproduccionDao = ReproduccionDao(
    this as AppDatabase,
  );
  late final ProduccionDao produccionDao = ProduccionDao(this as AppDatabase);
  late final MedicamentosDao medicamentosDao = MedicamentosDao(
    this as AppDatabase,
  );
  late final BitacoraDao bitacoraDao = BitacoraDao(this as AppDatabase);
  late final FinanzasDao finanzasDao = FinanzasDao(this as AppDatabase);
  late final LotesDao lotesDao = LotesDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ganado,
    ganadoFotos,
    eventosSalida,
    pesajes,
    medicamentos,
    eventosSanitarios,
    eventosReproductivos,
    lactancias,
    produccionLeche,
    bitacora,
    movimientosFinancieros,
    potreros,
    lotes,
    ganadoLotes,
    ganadoEstado,
    ganadoTipo,
    ganadoNumeroArete,
    ganadoFotosGanadoId,
    eventosSalidaGanadoId,
    pesajesGanadoId,
    eventosSanitariosGanadoId,
    eventosSanitariosLoteId,
    eventosReproductivosGanadoId,
    lactanciasGanadoIdIdx,
    produccionLecheGanadoId,
    produccionLecheLactanciaIdIdx,
    movimientosFinancierosFechaIdx,
    movimientosFinancierosGanadoIdIdx,
    potrerosNombreIdx,
    lotesNombreIdx,
    ganadoLotesGanadoIdIdx,
    ganadoLotesLoteIdIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ganado', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ganado', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ganado_fotos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('eventos_salida', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('pesajes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('eventos_sanitarios', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'medicamentos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('eventos_sanitarios', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('eventos_reproductivos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lactancias', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lactancias', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'eventos_reproductivos',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lactancias', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('produccion_leche', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lactancias',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('produccion_leche', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('movimientos_financieros', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'potreros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lotes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'ganado',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ganado_lotes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'lotes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ganado_lotes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$GanadoTableCreateCompanionBuilder =
    GanadoCompanion Function({
      Value<int> id,
      Value<String?> numeroArete,
      Value<String?> nombre,
      required String sexo,
      required String tipo,
      Value<String?> color,
      Value<DateTime?> fechaNacimiento,
      Value<String> estado,
      Value<DateTime> fechaRegistro,
      Value<String?> imagenUrl,
      Value<String?> notas,
      Value<int?> madreId,
      Value<int?> padreId,
      Value<String?> padreNombre,
      Value<bool> areteBoton,
      Value<bool> areteBandera,
      Value<String?> raza,
    });
typedef $$GanadoTableUpdateCompanionBuilder =
    GanadoCompanion Function({
      Value<int> id,
      Value<String?> numeroArete,
      Value<String?> nombre,
      Value<String> sexo,
      Value<String> tipo,
      Value<String?> color,
      Value<DateTime?> fechaNacimiento,
      Value<String> estado,
      Value<DateTime> fechaRegistro,
      Value<String?> imagenUrl,
      Value<String?> notas,
      Value<int?> madreId,
      Value<int?> padreId,
      Value<String?> padreNombre,
      Value<bool> areteBoton,
      Value<bool> areteBandera,
      Value<String?> raza,
    });

final class $$GanadoTableReferences
    extends BaseReferences<_$AppDatabase, $GanadoTable, GanadoData> {
  $$GanadoTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GanadoTable _madreIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.ganado.madreId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager? get madreId {
    final $_column = $_itemColumn<int>('madre_id');
    if ($_column == null) return null;
    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_madreIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GanadoTable _padreIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.ganado.padreId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager? get padreId {
    final $_column = $_itemColumn<int>('padre_id');
    if ($_column == null) return null;
    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_padreIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$GanadoFotosTable, List<GanadoFoto>>
  _ganadoFotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ganadoFotos,
    aliasName: $_aliasNameGenerator(db.ganado.id, db.ganadoFotos.ganadoId),
  );

  $$GanadoFotosTableProcessedTableManager get ganadoFotosRefs {
    final manager = $$GanadoFotosTableTableManager(
      $_db,
      $_db.ganadoFotos,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ganadoFotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventosSalidaTable, List<EventosSalidaData>>
  _eventosSalidaRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.eventosSalida,
    aliasName: $_aliasNameGenerator(db.ganado.id, db.eventosSalida.ganadoId),
  );

  $$EventosSalidaTableProcessedTableManager get eventosSalidaRefs {
    final manager = $$EventosSalidaTableTableManager(
      $_db,
      $_db.eventosSalida,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_eventosSalidaRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PesajesTable, List<Pesaje>> _pesajesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.pesajes,
    aliasName: $_aliasNameGenerator(db.ganado.id, db.pesajes.ganadoId),
  );

  $$PesajesTableProcessedTableManager get pesajesRefs {
    final manager = $$PesajesTableTableManager(
      $_db,
      $_db.pesajes,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_pesajesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EventosSanitariosTable, List<EventosSanitario>>
  _eventosSanitariosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventosSanitarios,
        aliasName: $_aliasNameGenerator(
          db.ganado.id,
          db.eventosSanitarios.ganadoId,
        ),
      );

  $$EventosSanitariosTableProcessedTableManager get eventosSanitariosRefs {
    final manager = $$EventosSanitariosTableTableManager(
      $_db,
      $_db.eventosSanitarios,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventosSanitariosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $EventosReproductivosTable,
    List<EventosReproductivo>
  >
  _eventosReproductivosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventosReproductivos,
        aliasName: $_aliasNameGenerator(
          db.ganado.id,
          db.eventosReproductivos.ganadoId,
        ),
      );

  $$EventosReproductivosTableProcessedTableManager
  get eventosReproductivosRefs {
    final manager = $$EventosReproductivosTableTableManager(
      $_db,
      $_db.eventosReproductivos,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventosReproductivosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProduccionLecheTable, List<ProduccionLecheData>>
  _produccionLecheRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.produccionLeche,
    aliasName: $_aliasNameGenerator(db.ganado.id, db.produccionLeche.ganadoId),
  );

  $$ProduccionLecheTableProcessedTableManager get produccionLecheRefs {
    final manager = $$ProduccionLecheTableTableManager(
      $_db,
      $_db.produccionLeche,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _produccionLecheRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $MovimientosFinancierosTable,
    List<MovimientosFinanciero>
  >
  _movimientosFinancierosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.movimientosFinancieros,
        aliasName: $_aliasNameGenerator(
          db.ganado.id,
          db.movimientosFinancieros.ganadoId,
        ),
      );

  $$MovimientosFinancierosTableProcessedTableManager
  get movimientosFinancierosRefs {
    final manager = $$MovimientosFinancierosTableTableManager(
      $_db,
      $_db.movimientosFinancieros,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _movimientosFinancierosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GanadoLotesTable, List<GanadoLote>>
  _ganadoLotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ganadoLotes,
    aliasName: $_aliasNameGenerator(db.ganado.id, db.ganadoLotes.ganadoId),
  );

  $$GanadoLotesTableProcessedTableManager get ganadoLotesRefs {
    final manager = $$GanadoLotesTableTableManager(
      $_db,
      $_db.ganadoLotes,
    ).filter((f) => f.ganadoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ganadoLotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GanadoTableFilterComposer
    extends Composer<_$AppDatabase, $GanadoTable> {
  $$GanadoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numeroArete => $composableBuilder(
    column: $table.numeroArete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sexo => $composableBuilder(
    column: $table.sexo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagenUrl => $composableBuilder(
    column: $table.imagenUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get padreNombre => $composableBuilder(
    column: $table.padreNombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get areteBoton => $composableBuilder(
    column: $table.areteBoton,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get areteBandera => $composableBuilder(
    column: $table.areteBandera,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raza => $composableBuilder(
    column: $table.raza,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get madreId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.madreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableFilterComposer get padreId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ganadoFotosRefs(
    Expression<bool> Function($$GanadoFotosTableFilterComposer f) f,
  ) {
    final $$GanadoFotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoFotos,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoFotosTableFilterComposer(
            $db: $db,
            $table: $db.ganadoFotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventosSalidaRefs(
    Expression<bool> Function($$EventosSalidaTableFilterComposer f) f,
  ) {
    final $$EventosSalidaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosSalida,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosSalidaTableFilterComposer(
            $db: $db,
            $table: $db.eventosSalida,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> pesajesRefs(
    Expression<bool> Function($$PesajesTableFilterComposer f) f,
  ) {
    final $$PesajesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pesajes,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PesajesTableFilterComposer(
            $db: $db,
            $table: $db.pesajes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventosSanitariosRefs(
    Expression<bool> Function($$EventosSanitariosTableFilterComposer f) f,
  ) {
    final $$EventosSanitariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosSanitarios,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosSanitariosTableFilterComposer(
            $db: $db,
            $table: $db.eventosSanitarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventosReproductivosRefs(
    Expression<bool> Function($$EventosReproductivosTableFilterComposer f) f,
  ) {
    final $$EventosReproductivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosReproductivos,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosReproductivosTableFilterComposer(
            $db: $db,
            $table: $db.eventosReproductivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> produccionLecheRefs(
    Expression<bool> Function($$ProduccionLecheTableFilterComposer f) f,
  ) {
    final $$ProduccionLecheTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produccionLeche,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduccionLecheTableFilterComposer(
            $db: $db,
            $table: $db.produccionLeche,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> movimientosFinancierosRefs(
    Expression<bool> Function($$MovimientosFinancierosTableFilterComposer f) f,
  ) {
    final $$MovimientosFinancierosTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimientosFinancieros,
          getReferencedColumn: (t) => t.ganadoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimientosFinancierosTableFilterComposer(
                $db: $db,
                $table: $db.movimientosFinancieros,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> ganadoLotesRefs(
    Expression<bool> Function($$GanadoLotesTableFilterComposer f) f,
  ) {
    final $$GanadoLotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoLotes,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoLotesTableFilterComposer(
            $db: $db,
            $table: $db.ganadoLotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GanadoTableOrderingComposer
    extends Composer<_$AppDatabase, $GanadoTable> {
  $$GanadoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numeroArete => $composableBuilder(
    column: $table.numeroArete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sexo => $composableBuilder(
    column: $table.sexo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagenUrl => $composableBuilder(
    column: $table.imagenUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get padreNombre => $composableBuilder(
    column: $table.padreNombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get areteBoton => $composableBuilder(
    column: $table.areteBoton,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get areteBandera => $composableBuilder(
    column: $table.areteBandera,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raza => $composableBuilder(
    column: $table.raza,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get madreId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.madreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableOrderingComposer get padreId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoTableAnnotationComposer
    extends Composer<_$AppDatabase, $GanadoTable> {
  $$GanadoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get numeroArete => $composableBuilder(
    column: $table.numeroArete,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get sexo =>
      $composableBuilder(column: $table.sexo, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagenUrl =>
      $composableBuilder(column: $table.imagenUrl, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<String> get padreNombre => $composableBuilder(
    column: $table.padreNombre,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get areteBoton => $composableBuilder(
    column: $table.areteBoton,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get areteBandera => $composableBuilder(
    column: $table.areteBandera,
    builder: (column) => column,
  );

  GeneratedColumn<String> get raza =>
      $composableBuilder(column: $table.raza, builder: (column) => column);

  $$GanadoTableAnnotationComposer get madreId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.madreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableAnnotationComposer get padreId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.padreId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ganadoFotosRefs<T extends Object>(
    Expression<T> Function($$GanadoFotosTableAnnotationComposer a) f,
  ) {
    final $$GanadoFotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoFotos,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoFotosTableAnnotationComposer(
            $db: $db,
            $table: $db.ganadoFotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventosSalidaRefs<T extends Object>(
    Expression<T> Function($$EventosSalidaTableAnnotationComposer a) f,
  ) {
    final $$EventosSalidaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosSalida,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosSalidaTableAnnotationComposer(
            $db: $db,
            $table: $db.eventosSalida,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> pesajesRefs<T extends Object>(
    Expression<T> Function($$PesajesTableAnnotationComposer a) f,
  ) {
    final $$PesajesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pesajes,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PesajesTableAnnotationComposer(
            $db: $db,
            $table: $db.pesajes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventosSanitariosRefs<T extends Object>(
    Expression<T> Function($$EventosSanitariosTableAnnotationComposer a) f,
  ) {
    final $$EventosSanitariosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.eventosSanitarios,
          getReferencedColumn: (t) => t.ganadoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosSanitariosTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosSanitarios,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> eventosReproductivosRefs<T extends Object>(
    Expression<T> Function($$EventosReproductivosTableAnnotationComposer a) f,
  ) {
    final $$EventosReproductivosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.eventosReproductivos,
          getReferencedColumn: (t) => t.ganadoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosReproductivosTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosReproductivos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> produccionLecheRefs<T extends Object>(
    Expression<T> Function($$ProduccionLecheTableAnnotationComposer a) f,
  ) {
    final $$ProduccionLecheTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produccionLeche,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduccionLecheTableAnnotationComposer(
            $db: $db,
            $table: $db.produccionLeche,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> movimientosFinancierosRefs<T extends Object>(
    Expression<T> Function($$MovimientosFinancierosTableAnnotationComposer a) f,
  ) {
    final $$MovimientosFinancierosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.movimientosFinancieros,
          getReferencedColumn: (t) => t.ganadoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MovimientosFinancierosTableAnnotationComposer(
                $db: $db,
                $table: $db.movimientosFinancieros,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> ganadoLotesRefs<T extends Object>(
    Expression<T> Function($$GanadoLotesTableAnnotationComposer a) f,
  ) {
    final $$GanadoLotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoLotes,
      getReferencedColumn: (t) => t.ganadoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoLotesTableAnnotationComposer(
            $db: $db,
            $table: $db.ganadoLotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GanadoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GanadoTable,
          GanadoData,
          $$GanadoTableFilterComposer,
          $$GanadoTableOrderingComposer,
          $$GanadoTableAnnotationComposer,
          $$GanadoTableCreateCompanionBuilder,
          $$GanadoTableUpdateCompanionBuilder,
          (GanadoData, $$GanadoTableReferences),
          GanadoData,
          PrefetchHooks Function({
            bool madreId,
            bool padreId,
            bool ganadoFotosRefs,
            bool eventosSalidaRefs,
            bool pesajesRefs,
            bool eventosSanitariosRefs,
            bool eventosReproductivosRefs,
            bool produccionLecheRefs,
            bool movimientosFinancierosRefs,
            bool ganadoLotesRefs,
          })
        > {
  $$GanadoTableTableManager(_$AppDatabase db, $GanadoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GanadoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GanadoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GanadoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> numeroArete = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                Value<String> sexo = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
                Value<String?> imagenUrl = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<int?> madreId = const Value.absent(),
                Value<int?> padreId = const Value.absent(),
                Value<String?> padreNombre = const Value.absent(),
                Value<bool> areteBoton = const Value.absent(),
                Value<bool> areteBandera = const Value.absent(),
                Value<String?> raza = const Value.absent(),
              }) => GanadoCompanion(
                id: id,
                numeroArete: numeroArete,
                nombre: nombre,
                sexo: sexo,
                tipo: tipo,
                color: color,
                fechaNacimiento: fechaNacimiento,
                estado: estado,
                fechaRegistro: fechaRegistro,
                imagenUrl: imagenUrl,
                notas: notas,
                madreId: madreId,
                padreId: padreId,
                padreNombre: padreNombre,
                areteBoton: areteBoton,
                areteBandera: areteBandera,
                raza: raza,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> numeroArete = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                required String sexo,
                required String tipo,
                Value<String?> color = const Value.absent(),
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
                Value<String?> imagenUrl = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<int?> madreId = const Value.absent(),
                Value<int?> padreId = const Value.absent(),
                Value<String?> padreNombre = const Value.absent(),
                Value<bool> areteBoton = const Value.absent(),
                Value<bool> areteBandera = const Value.absent(),
                Value<String?> raza = const Value.absent(),
              }) => GanadoCompanion.insert(
                id: id,
                numeroArete: numeroArete,
                nombre: nombre,
                sexo: sexo,
                tipo: tipo,
                color: color,
                fechaNacimiento: fechaNacimiento,
                estado: estado,
                fechaRegistro: fechaRegistro,
                imagenUrl: imagenUrl,
                notas: notas,
                madreId: madreId,
                padreId: padreId,
                padreNombre: padreNombre,
                areteBoton: areteBoton,
                areteBandera: areteBandera,
                raza: raza,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$GanadoTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                madreId = false,
                padreId = false,
                ganadoFotosRefs = false,
                eventosSalidaRefs = false,
                pesajesRefs = false,
                eventosSanitariosRefs = false,
                eventosReproductivosRefs = false,
                produccionLecheRefs = false,
                movimientosFinancierosRefs = false,
                ganadoLotesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ganadoFotosRefs) db.ganadoFotos,
                    if (eventosSalidaRefs) db.eventosSalida,
                    if (pesajesRefs) db.pesajes,
                    if (eventosSanitariosRefs) db.eventosSanitarios,
                    if (eventosReproductivosRefs) db.eventosReproductivos,
                    if (produccionLecheRefs) db.produccionLeche,
                    if (movimientosFinancierosRefs) db.movimientosFinancieros,
                    if (ganadoLotesRefs) db.ganadoLotes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (madreId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.madreId,
                                    referencedTable: $$GanadoTableReferences
                                        ._madreIdTable(db),
                                    referencedColumn: $$GanadoTableReferences
                                        ._madreIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (padreId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.padreId,
                                    referencedTable: $$GanadoTableReferences
                                        ._padreIdTable(db),
                                    referencedColumn: $$GanadoTableReferences
                                        ._padreIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ganadoFotosRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          GanadoFoto
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._ganadoFotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).ganadoFotosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventosSalidaRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          EventosSalidaData
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._eventosSalidaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).eventosSalidaRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (pesajesRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          Pesaje
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._pesajesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).pesajesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventosSanitariosRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          EventosSanitario
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._eventosSanitariosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).eventosSanitariosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventosReproductivosRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          EventosReproductivo
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._eventosReproductivosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).eventosReproductivosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (produccionLecheRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          ProduccionLecheData
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._produccionLecheRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).produccionLecheRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (movimientosFinancierosRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          MovimientosFinanciero
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._movimientosFinancierosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).movimientosFinancierosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (ganadoLotesRefs)
                        await $_getPrefetchedData<
                          GanadoData,
                          $GanadoTable,
                          GanadoLote
                        >(
                          currentTable: table,
                          referencedTable: $$GanadoTableReferences
                              ._ganadoLotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GanadoTableReferences(
                                db,
                                table,
                                p0,
                              ).ganadoLotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.ganadoId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GanadoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GanadoTable,
      GanadoData,
      $$GanadoTableFilterComposer,
      $$GanadoTableOrderingComposer,
      $$GanadoTableAnnotationComposer,
      $$GanadoTableCreateCompanionBuilder,
      $$GanadoTableUpdateCompanionBuilder,
      (GanadoData, $$GanadoTableReferences),
      GanadoData,
      PrefetchHooks Function({
        bool madreId,
        bool padreId,
        bool ganadoFotosRefs,
        bool eventosSalidaRefs,
        bool pesajesRefs,
        bool eventosSanitariosRefs,
        bool eventosReproductivosRefs,
        bool produccionLecheRefs,
        bool movimientosFinancierosRefs,
        bool ganadoLotesRefs,
      })
    >;
typedef $$GanadoFotosTableCreateCompanionBuilder =
    GanadoFotosCompanion Function({
      Value<int> id,
      required int ganadoId,
      required String fotoPath,
      Value<DateTime> fechaCaptura,
      Value<String?> nota,
    });
typedef $$GanadoFotosTableUpdateCompanionBuilder =
    GanadoFotosCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<String> fotoPath,
      Value<DateTime> fechaCaptura,
      Value<String?> nota,
    });

final class $$GanadoFotosTableReferences
    extends BaseReferences<_$AppDatabase, $GanadoFotosTable, GanadoFoto> {
  $$GanadoFotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.ganadoFotos.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GanadoFotosTableFilterComposer
    extends Composer<_$AppDatabase, $GanadoFotosTable> {
  $$GanadoFotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCaptura => $composableBuilder(
    column: $table.fechaCaptura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoFotosTableOrderingComposer
    extends Composer<_$AppDatabase, $GanadoFotosTable> {
  $$GanadoFotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCaptura => $composableBuilder(
    column: $table.fechaCaptura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoFotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $GanadoFotosTable> {
  $$GanadoFotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCaptura => $composableBuilder(
    column: $table.fechaCaptura,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoFotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GanadoFotosTable,
          GanadoFoto,
          $$GanadoFotosTableFilterComposer,
          $$GanadoFotosTableOrderingComposer,
          $$GanadoFotosTableAnnotationComposer,
          $$GanadoFotosTableCreateCompanionBuilder,
          $$GanadoFotosTableUpdateCompanionBuilder,
          (GanadoFoto, $$GanadoFotosTableReferences),
          GanadoFoto,
          PrefetchHooks Function({bool ganadoId})
        > {
  $$GanadoFotosTableTableManager(_$AppDatabase db, $GanadoFotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GanadoFotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GanadoFotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GanadoFotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<String> fotoPath = const Value.absent(),
                Value<DateTime> fechaCaptura = const Value.absent(),
                Value<String?> nota = const Value.absent(),
              }) => GanadoFotosCompanion(
                id: id,
                ganadoId: ganadoId,
                fotoPath: fotoPath,
                fechaCaptura: fechaCaptura,
                nota: nota,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required String fotoPath,
                Value<DateTime> fechaCaptura = const Value.absent(),
                Value<String?> nota = const Value.absent(),
              }) => GanadoFotosCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                fotoPath: fotoPath,
                fechaCaptura: fechaCaptura,
                nota: nota,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GanadoFotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable: $$GanadoFotosTableReferences
                                    ._ganadoIdTable(db),
                                referencedColumn: $$GanadoFotosTableReferences
                                    ._ganadoIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GanadoFotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GanadoFotosTable,
      GanadoFoto,
      $$GanadoFotosTableFilterComposer,
      $$GanadoFotosTableOrderingComposer,
      $$GanadoFotosTableAnnotationComposer,
      $$GanadoFotosTableCreateCompanionBuilder,
      $$GanadoFotosTableUpdateCompanionBuilder,
      (GanadoFoto, $$GanadoFotosTableReferences),
      GanadoFoto,
      PrefetchHooks Function({bool ganadoId})
    >;
typedef $$EventosSalidaTableCreateCompanionBuilder =
    EventosSalidaCompanion Function({
      Value<int> id,
      required int ganadoId,
      required String tipoEvento,
      required DateTime fechaEvento,
      Value<String?> observaciones,
      Value<String?> tipoVenta,
      Value<double?> precioTotal,
      Value<double?> pesoFinal,
      Value<double?> precioPorKilo,
      Value<String?> comprador,
      Value<String?> causaMuerte,
    });
typedef $$EventosSalidaTableUpdateCompanionBuilder =
    EventosSalidaCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<String> tipoEvento,
      Value<DateTime> fechaEvento,
      Value<String?> observaciones,
      Value<String?> tipoVenta,
      Value<double?> precioTotal,
      Value<double?> pesoFinal,
      Value<double?> precioPorKilo,
      Value<String?> comprador,
      Value<String?> causaMuerte,
    });

final class $$EventosSalidaTableReferences
    extends
        BaseReferences<_$AppDatabase, $EventosSalidaTable, EventosSalidaData> {
  $$EventosSalidaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.eventosSalida.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventosSalidaTableFilterComposer
    extends Composer<_$AppDatabase, $EventosSalidaTable> {
  $$EventosSalidaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoVenta => $composableBuilder(
    column: $table.tipoVenta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precioTotal => $composableBuilder(
    column: $table.precioTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pesoFinal => $composableBuilder(
    column: $table.pesoFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get precioPorKilo => $composableBuilder(
    column: $table.precioPorKilo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get comprador => $composableBuilder(
    column: $table.comprador,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get causaMuerte => $composableBuilder(
    column: $table.causaMuerte,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSalidaTableOrderingComposer
    extends Composer<_$AppDatabase, $EventosSalidaTable> {
  $$EventosSalidaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoVenta => $composableBuilder(
    column: $table.tipoVenta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precioTotal => $composableBuilder(
    column: $table.precioTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pesoFinal => $composableBuilder(
    column: $table.pesoFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get precioPorKilo => $composableBuilder(
    column: $table.precioPorKilo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get comprador => $composableBuilder(
    column: $table.comprador,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get causaMuerte => $composableBuilder(
    column: $table.causaMuerte,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSalidaTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventosSalidaTable> {
  $$EventosSalidaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipoVenta =>
      $composableBuilder(column: $table.tipoVenta, builder: (column) => column);

  GeneratedColumn<double> get precioTotal => $composableBuilder(
    column: $table.precioTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pesoFinal =>
      $composableBuilder(column: $table.pesoFinal, builder: (column) => column);

  GeneratedColumn<double> get precioPorKilo => $composableBuilder(
    column: $table.precioPorKilo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get comprador =>
      $composableBuilder(column: $table.comprador, builder: (column) => column);

  GeneratedColumn<String> get causaMuerte => $composableBuilder(
    column: $table.causaMuerte,
    builder: (column) => column,
  );

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSalidaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventosSalidaTable,
          EventosSalidaData,
          $$EventosSalidaTableFilterComposer,
          $$EventosSalidaTableOrderingComposer,
          $$EventosSalidaTableAnnotationComposer,
          $$EventosSalidaTableCreateCompanionBuilder,
          $$EventosSalidaTableUpdateCompanionBuilder,
          (EventosSalidaData, $$EventosSalidaTableReferences),
          EventosSalidaData,
          PrefetchHooks Function({bool ganadoId})
        > {
  $$EventosSalidaTableTableManager(_$AppDatabase db, $EventosSalidaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosSalidaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosSalidaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosSalidaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<String> tipoEvento = const Value.absent(),
                Value<DateTime> fechaEvento = const Value.absent(),
                Value<String?> observaciones = const Value.absent(),
                Value<String?> tipoVenta = const Value.absent(),
                Value<double?> precioTotal = const Value.absent(),
                Value<double?> pesoFinal = const Value.absent(),
                Value<double?> precioPorKilo = const Value.absent(),
                Value<String?> comprador = const Value.absent(),
                Value<String?> causaMuerte = const Value.absent(),
              }) => EventosSalidaCompanion(
                id: id,
                ganadoId: ganadoId,
                tipoEvento: tipoEvento,
                fechaEvento: fechaEvento,
                observaciones: observaciones,
                tipoVenta: tipoVenta,
                precioTotal: precioTotal,
                pesoFinal: pesoFinal,
                precioPorKilo: precioPorKilo,
                comprador: comprador,
                causaMuerte: causaMuerte,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required String tipoEvento,
                required DateTime fechaEvento,
                Value<String?> observaciones = const Value.absent(),
                Value<String?> tipoVenta = const Value.absent(),
                Value<double?> precioTotal = const Value.absent(),
                Value<double?> pesoFinal = const Value.absent(),
                Value<double?> precioPorKilo = const Value.absent(),
                Value<String?> comprador = const Value.absent(),
                Value<String?> causaMuerte = const Value.absent(),
              }) => EventosSalidaCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                tipoEvento: tipoEvento,
                fechaEvento: fechaEvento,
                observaciones: observaciones,
                tipoVenta: tipoVenta,
                precioTotal: precioTotal,
                pesoFinal: pesoFinal,
                precioPorKilo: precioPorKilo,
                comprador: comprador,
                causaMuerte: causaMuerte,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventosSalidaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable: $$EventosSalidaTableReferences
                                    ._ganadoIdTable(db),
                                referencedColumn: $$EventosSalidaTableReferences
                                    ._ganadoIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventosSalidaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventosSalidaTable,
      EventosSalidaData,
      $$EventosSalidaTableFilterComposer,
      $$EventosSalidaTableOrderingComposer,
      $$EventosSalidaTableAnnotationComposer,
      $$EventosSalidaTableCreateCompanionBuilder,
      $$EventosSalidaTableUpdateCompanionBuilder,
      (EventosSalidaData, $$EventosSalidaTableReferences),
      EventosSalidaData,
      PrefetchHooks Function({bool ganadoId})
    >;
typedef $$PesajesTableCreateCompanionBuilder =
    PesajesCompanion Function({
      Value<int> id,
      required int ganadoId,
      required DateTime fecha,
      required double peso,
      Value<String?> notas,
    });
typedef $$PesajesTableUpdateCompanionBuilder =
    PesajesCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<DateTime> fecha,
      Value<double> peso,
      Value<String?> notas,
    });

final class $$PesajesTableReferences
    extends BaseReferences<_$AppDatabase, $PesajesTable, Pesaje> {
  $$PesajesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.pesajes.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PesajesTableFilterComposer
    extends Composer<_$AppDatabase, $PesajesTable> {
  $$PesajesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get peso => $composableBuilder(
    column: $table.peso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PesajesTableOrderingComposer
    extends Composer<_$AppDatabase, $PesajesTable> {
  $$PesajesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get peso => $composableBuilder(
    column: $table.peso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PesajesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PesajesTable> {
  $$PesajesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<double> get peso =>
      $composableBuilder(column: $table.peso, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PesajesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PesajesTable,
          Pesaje,
          $$PesajesTableFilterComposer,
          $$PesajesTableOrderingComposer,
          $$PesajesTableAnnotationComposer,
          $$PesajesTableCreateCompanionBuilder,
          $$PesajesTableUpdateCompanionBuilder,
          (Pesaje, $$PesajesTableReferences),
          Pesaje,
          PrefetchHooks Function({bool ganadoId})
        > {
  $$PesajesTableTableManager(_$AppDatabase db, $PesajesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PesajesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PesajesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PesajesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<double> peso = const Value.absent(),
                Value<String?> notas = const Value.absent(),
              }) => PesajesCompanion(
                id: id,
                ganadoId: ganadoId,
                fecha: fecha,
                peso: peso,
                notas: notas,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required DateTime fecha,
                required double peso,
                Value<String?> notas = const Value.absent(),
              }) => PesajesCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                fecha: fecha,
                peso: peso,
                notas: notas,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PesajesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable: $$PesajesTableReferences
                                    ._ganadoIdTable(db),
                                referencedColumn: $$PesajesTableReferences
                                    ._ganadoIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PesajesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PesajesTable,
      Pesaje,
      $$PesajesTableFilterComposer,
      $$PesajesTableOrderingComposer,
      $$PesajesTableAnnotationComposer,
      $$PesajesTableCreateCompanionBuilder,
      $$PesajesTableUpdateCompanionBuilder,
      (Pesaje, $$PesajesTableReferences),
      Pesaje,
      PrefetchHooks Function({bool ganadoId})
    >;
typedef $$MedicamentosTableCreateCompanionBuilder =
    MedicamentosCompanion Function({
      Value<int> id,
      required String nombre,
      Value<String?> descripcion,
      Value<String?> imagenUrl,
      Value<DateTime> fechaRegistro,
    });
typedef $$MedicamentosTableUpdateCompanionBuilder =
    MedicamentosCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String?> descripcion,
      Value<String?> imagenUrl,
      Value<DateTime> fechaRegistro,
    });

final class $$MedicamentosTableReferences
    extends BaseReferences<_$AppDatabase, $MedicamentosTable, Medicamento> {
  $$MedicamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EventosSanitariosTable, List<EventosSanitario>>
  _eventosSanitariosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.eventosSanitarios,
        aliasName: $_aliasNameGenerator(
          db.medicamentos.id,
          db.eventosSanitarios.medicamentoId,
        ),
      );

  $$EventosSanitariosTableProcessedTableManager get eventosSanitariosRefs {
    final manager = $$EventosSanitariosTableTableManager(
      $_db,
      $_db.eventosSanitarios,
    ).filter((f) => f.medicamentoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventosSanitariosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MedicamentosTableFilterComposer
    extends Composer<_$AppDatabase, $MedicamentosTable> {
  $$MedicamentosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagenUrl => $composableBuilder(
    column: $table.imagenUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> eventosSanitariosRefs(
    Expression<bool> Function($$EventosSanitariosTableFilterComposer f) f,
  ) {
    final $$EventosSanitariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosSanitarios,
      getReferencedColumn: (t) => t.medicamentoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosSanitariosTableFilterComposer(
            $db: $db,
            $table: $db.eventosSanitarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MedicamentosTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicamentosTable> {
  $$MedicamentosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagenUrl => $composableBuilder(
    column: $table.imagenUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicamentosTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicamentosTable> {
  $$MedicamentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imagenUrl =>
      $composableBuilder(column: $table.imagenUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );

  Expression<T> eventosSanitariosRefs<T extends Object>(
    Expression<T> Function($$EventosSanitariosTableAnnotationComposer a) f,
  ) {
    final $$EventosSanitariosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.eventosSanitarios,
          getReferencedColumn: (t) => t.medicamentoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosSanitariosTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosSanitarios,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MedicamentosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicamentosTable,
          Medicamento,
          $$MedicamentosTableFilterComposer,
          $$MedicamentosTableOrderingComposer,
          $$MedicamentosTableAnnotationComposer,
          $$MedicamentosTableCreateCompanionBuilder,
          $$MedicamentosTableUpdateCompanionBuilder,
          (Medicamento, $$MedicamentosTableReferences),
          Medicamento,
          PrefetchHooks Function({bool eventosSanitariosRefs})
        > {
  $$MedicamentosTableTableManager(_$AppDatabase db, $MedicamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicamentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> descripcion = const Value.absent(),
                Value<String?> imagenUrl = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => MedicamentosCompanion(
                id: id,
                nombre: nombre,
                descripcion: descripcion,
                imagenUrl: imagenUrl,
                fechaRegistro: fechaRegistro,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<String?> descripcion = const Value.absent(),
                Value<String?> imagenUrl = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => MedicamentosCompanion.insert(
                id: id,
                nombre: nombre,
                descripcion: descripcion,
                imagenUrl: imagenUrl,
                fechaRegistro: fechaRegistro,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MedicamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventosSanitariosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (eventosSanitariosRefs) db.eventosSanitarios,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (eventosSanitariosRefs)
                    await $_getPrefetchedData<
                      Medicamento,
                      $MedicamentosTable,
                      EventosSanitario
                    >(
                      currentTable: table,
                      referencedTable: $$MedicamentosTableReferences
                          ._eventosSanitariosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MedicamentosTableReferences(
                            db,
                            table,
                            p0,
                          ).eventosSanitariosRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.medicamentoId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MedicamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicamentosTable,
      Medicamento,
      $$MedicamentosTableFilterComposer,
      $$MedicamentosTableOrderingComposer,
      $$MedicamentosTableAnnotationComposer,
      $$MedicamentosTableCreateCompanionBuilder,
      $$MedicamentosTableUpdateCompanionBuilder,
      (Medicamento, $$MedicamentosTableReferences),
      Medicamento,
      PrefetchHooks Function({bool eventosSanitariosRefs})
    >;
typedef $$EventosSanitariosTableCreateCompanionBuilder =
    EventosSanitariosCompanion Function({
      Value<int> id,
      required int ganadoId,
      Value<int?> medicamentoId,
      required DateTime fecha,
      required String tipo,
      required String producto,
      Value<String?> dosis,
      Value<String?> observaciones,
      Value<DateTime?> proximaDosis,
      Value<bool> esLote,
      Value<String?> loteId,
    });
typedef $$EventosSanitariosTableUpdateCompanionBuilder =
    EventosSanitariosCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<int?> medicamentoId,
      Value<DateTime> fecha,
      Value<String> tipo,
      Value<String> producto,
      Value<String?> dosis,
      Value<String?> observaciones,
      Value<DateTime?> proximaDosis,
      Value<bool> esLote,
      Value<String?> loteId,
    });

final class $$EventosSanitariosTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EventosSanitariosTable,
          EventosSanitario
        > {
  $$EventosSanitariosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.eventosSanitarios.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MedicamentosTable _medicamentoIdTable(_$AppDatabase db) =>
      db.medicamentos.createAlias(
        $_aliasNameGenerator(
          db.eventosSanitarios.medicamentoId,
          db.medicamentos.id,
        ),
      );

  $$MedicamentosTableProcessedTableManager? get medicamentoId {
    final $_column = $_itemColumn<int>('medicamento_id');
    if ($_column == null) return null;
    final manager = $$MedicamentosTableTableManager(
      $_db,
      $_db.medicamentos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicamentoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventosSanitariosTableFilterComposer
    extends Composer<_$AppDatabase, $EventosSanitariosTable> {
  $$EventosSanitariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get producto => $composableBuilder(
    column: $table.producto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dosis => $composableBuilder(
    column: $table.dosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proximaDosis => $composableBuilder(
    column: $table.proximaDosis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esLote => $composableBuilder(
    column: $table.esLote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicamentosTableFilterComposer get medicamentoId {
    final $$MedicamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicamentoId,
      referencedTable: $db.medicamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicamentosTableFilterComposer(
            $db: $db,
            $table: $db.medicamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSanitariosTableOrderingComposer
    extends Composer<_$AppDatabase, $EventosSanitariosTable> {
  $$EventosSanitariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get producto => $composableBuilder(
    column: $table.producto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dosis => $composableBuilder(
    column: $table.dosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proximaDosis => $composableBuilder(
    column: $table.proximaDosis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esLote => $composableBuilder(
    column: $table.esLote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicamentosTableOrderingComposer get medicamentoId {
    final $$MedicamentosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicamentoId,
      referencedTable: $db.medicamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicamentosTableOrderingComposer(
            $db: $db,
            $table: $db.medicamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSanitariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventosSanitariosTable> {
  $$EventosSanitariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get producto =>
      $composableBuilder(column: $table.producto, builder: (column) => column);

  GeneratedColumn<String> get dosis =>
      $composableBuilder(column: $table.dosis, builder: (column) => column);

  GeneratedColumn<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get proximaDosis => $composableBuilder(
    column: $table.proximaDosis,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esLote =>
      $composableBuilder(column: $table.esLote, builder: (column) => column);

  GeneratedColumn<String> get loteId =>
      $composableBuilder(column: $table.loteId, builder: (column) => column);

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MedicamentosTableAnnotationComposer get medicamentoId {
    final $$MedicamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.medicamentoId,
      referencedTable: $db.medicamentos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MedicamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.medicamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosSanitariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventosSanitariosTable,
          EventosSanitario,
          $$EventosSanitariosTableFilterComposer,
          $$EventosSanitariosTableOrderingComposer,
          $$EventosSanitariosTableAnnotationComposer,
          $$EventosSanitariosTableCreateCompanionBuilder,
          $$EventosSanitariosTableUpdateCompanionBuilder,
          (EventosSanitario, $$EventosSanitariosTableReferences),
          EventosSanitario,
          PrefetchHooks Function({bool ganadoId, bool medicamentoId})
        > {
  $$EventosSanitariosTableTableManager(
    _$AppDatabase db,
    $EventosSanitariosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosSanitariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosSanitariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosSanitariosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<int?> medicamentoId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> producto = const Value.absent(),
                Value<String?> dosis = const Value.absent(),
                Value<String?> observaciones = const Value.absent(),
                Value<DateTime?> proximaDosis = const Value.absent(),
                Value<bool> esLote = const Value.absent(),
                Value<String?> loteId = const Value.absent(),
              }) => EventosSanitariosCompanion(
                id: id,
                ganadoId: ganadoId,
                medicamentoId: medicamentoId,
                fecha: fecha,
                tipo: tipo,
                producto: producto,
                dosis: dosis,
                observaciones: observaciones,
                proximaDosis: proximaDosis,
                esLote: esLote,
                loteId: loteId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                Value<int?> medicamentoId = const Value.absent(),
                required DateTime fecha,
                required String tipo,
                required String producto,
                Value<String?> dosis = const Value.absent(),
                Value<String?> observaciones = const Value.absent(),
                Value<DateTime?> proximaDosis = const Value.absent(),
                Value<bool> esLote = const Value.absent(),
                Value<String?> loteId = const Value.absent(),
              }) => EventosSanitariosCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                medicamentoId: medicamentoId,
                fecha: fecha,
                tipo: tipo,
                producto: producto,
                dosis: dosis,
                observaciones: observaciones,
                proximaDosis: proximaDosis,
                esLote: esLote,
                loteId: loteId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventosSanitariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false, medicamentoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable:
                                    $$EventosSanitariosTableReferences
                                        ._ganadoIdTable(db),
                                referencedColumn:
                                    $$EventosSanitariosTableReferences
                                        ._ganadoIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (medicamentoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.medicamentoId,
                                referencedTable:
                                    $$EventosSanitariosTableReferences
                                        ._medicamentoIdTable(db),
                                referencedColumn:
                                    $$EventosSanitariosTableReferences
                                        ._medicamentoIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventosSanitariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventosSanitariosTable,
      EventosSanitario,
      $$EventosSanitariosTableFilterComposer,
      $$EventosSanitariosTableOrderingComposer,
      $$EventosSanitariosTableAnnotationComposer,
      $$EventosSanitariosTableCreateCompanionBuilder,
      $$EventosSanitariosTableUpdateCompanionBuilder,
      (EventosSanitario, $$EventosSanitariosTableReferences),
      EventosSanitario,
      PrefetchHooks Function({bool ganadoId, bool medicamentoId})
    >;
typedef $$EventosReproductivosTableCreateCompanionBuilder =
    EventosReproductivosCompanion Function({
      Value<int> id,
      required int ganadoId,
      required String tipoEvento,
      required DateTime fechaEvento,
      Value<String?> resultado,
      Value<DateTime?> fechaProbableParto,
      Value<String?> observaciones,
    });
typedef $$EventosReproductivosTableUpdateCompanionBuilder =
    EventosReproductivosCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<String> tipoEvento,
      Value<DateTime> fechaEvento,
      Value<String?> resultado,
      Value<DateTime?> fechaProbableParto,
      Value<String?> observaciones,
    });

final class $$EventosReproductivosTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $EventosReproductivosTable,
          EventosReproductivo
        > {
  $$EventosReproductivosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.eventosReproductivos.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LactanciasTable, List<Lactancia>>
  _lactanciasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lactancias,
    aliasName: $_aliasNameGenerator(
      db.eventosReproductivos.id,
      db.lactancias.partoEventoId,
    ),
  );

  $$LactanciasTableProcessedTableManager get lactanciasRefs {
    final manager = $$LactanciasTableTableManager(
      $_db,
      $_db.lactancias,
    ).filter((f) => f.partoEventoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lactanciasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EventosReproductivosTableFilterComposer
    extends Composer<_$AppDatabase, $EventosReproductivosTable> {
  $$EventosReproductivosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaProbableParto => $composableBuilder(
    column: $table.fechaProbableParto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lactanciasRefs(
    Expression<bool> Function($$LactanciasTableFilterComposer f) f,
  ) {
    final $$LactanciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lactancias,
      getReferencedColumn: (t) => t.partoEventoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LactanciasTableFilterComposer(
            $db: $db,
            $table: $db.lactancias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventosReproductivosTableOrderingComposer
    extends Composer<_$AppDatabase, $EventosReproductivosTable> {
  $$EventosReproductivosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultado => $composableBuilder(
    column: $table.resultado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaProbableParto => $composableBuilder(
    column: $table.fechaProbableParto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosReproductivosTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventosReproductivosTable> {
  $$EventosReproductivosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipoEvento => $composableBuilder(
    column: $table.tipoEvento,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaEvento => $composableBuilder(
    column: $table.fechaEvento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultado =>
      $composableBuilder(column: $table.resultado, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaProbableParto => $composableBuilder(
    column: $table.fechaProbableParto,
    builder: (column) => column,
  );

  GeneratedColumn<String> get observaciones => $composableBuilder(
    column: $table.observaciones,
    builder: (column) => column,
  );

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lactanciasRefs<T extends Object>(
    Expression<T> Function($$LactanciasTableAnnotationComposer a) f,
  ) {
    final $$LactanciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lactancias,
      getReferencedColumn: (t) => t.partoEventoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LactanciasTableAnnotationComposer(
            $db: $db,
            $table: $db.lactancias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventosReproductivosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventosReproductivosTable,
          EventosReproductivo,
          $$EventosReproductivosTableFilterComposer,
          $$EventosReproductivosTableOrderingComposer,
          $$EventosReproductivosTableAnnotationComposer,
          $$EventosReproductivosTableCreateCompanionBuilder,
          $$EventosReproductivosTableUpdateCompanionBuilder,
          (EventosReproductivo, $$EventosReproductivosTableReferences),
          EventosReproductivo,
          PrefetchHooks Function({bool ganadoId, bool lactanciasRefs})
        > {
  $$EventosReproductivosTableTableManager(
    _$AppDatabase db,
    $EventosReproductivosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosReproductivosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosReproductivosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EventosReproductivosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<String> tipoEvento = const Value.absent(),
                Value<DateTime> fechaEvento = const Value.absent(),
                Value<String?> resultado = const Value.absent(),
                Value<DateTime?> fechaProbableParto = const Value.absent(),
                Value<String?> observaciones = const Value.absent(),
              }) => EventosReproductivosCompanion(
                id: id,
                ganadoId: ganadoId,
                tipoEvento: tipoEvento,
                fechaEvento: fechaEvento,
                resultado: resultado,
                fechaProbableParto: fechaProbableParto,
                observaciones: observaciones,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required String tipoEvento,
                required DateTime fechaEvento,
                Value<String?> resultado = const Value.absent(),
                Value<DateTime?> fechaProbableParto = const Value.absent(),
                Value<String?> observaciones = const Value.absent(),
              }) => EventosReproductivosCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                tipoEvento: tipoEvento,
                fechaEvento: fechaEvento,
                resultado: resultado,
                fechaProbableParto: fechaProbableParto,
                observaciones: observaciones,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventosReproductivosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false, lactanciasRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (lactanciasRefs) db.lactancias],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable:
                                    $$EventosReproductivosTableReferences
                                        ._ganadoIdTable(db),
                                referencedColumn:
                                    $$EventosReproductivosTableReferences
                                        ._ganadoIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (lactanciasRefs)
                    await $_getPrefetchedData<
                      EventosReproductivo,
                      $EventosReproductivosTable,
                      Lactancia
                    >(
                      currentTable: table,
                      referencedTable: $$EventosReproductivosTableReferences
                          ._lactanciasRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EventosReproductivosTableReferences(
                            db,
                            table,
                            p0,
                          ).lactanciasRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.partoEventoId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EventosReproductivosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventosReproductivosTable,
      EventosReproductivo,
      $$EventosReproductivosTableFilterComposer,
      $$EventosReproductivosTableOrderingComposer,
      $$EventosReproductivosTableAnnotationComposer,
      $$EventosReproductivosTableCreateCompanionBuilder,
      $$EventosReproductivosTableUpdateCompanionBuilder,
      (EventosReproductivo, $$EventosReproductivosTableReferences),
      EventosReproductivo,
      PrefetchHooks Function({bool ganadoId, bool lactanciasRefs})
    >;
typedef $$LactanciasTableCreateCompanionBuilder =
    LactanciasCompanion Function({
      Value<int> id,
      required int ganadoId,
      required DateTime fechaInicio,
      Value<DateTime?> fechaFin,
      Value<int?> criaId,
      Value<int?> partoEventoId,
      Value<String> nombreReferencia,
      Value<String> estado,
      Value<String?> notas,
      Value<DateTime> fechaCreacion,
    });
typedef $$LactanciasTableUpdateCompanionBuilder =
    LactanciasCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<DateTime> fechaInicio,
      Value<DateTime?> fechaFin,
      Value<int?> criaId,
      Value<int?> partoEventoId,
      Value<String> nombreReferencia,
      Value<String> estado,
      Value<String?> notas,
      Value<DateTime> fechaCreacion,
    });

final class $$LactanciasTableReferences
    extends BaseReferences<_$AppDatabase, $LactanciasTable, Lactancia> {
  $$LactanciasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.lactancias.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GanadoTable _criaIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.lactancias.criaId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager? get criaId {
    final $_column = $_itemColumn<int>('cria_id');
    if ($_column == null) return null;
    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_criaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EventosReproductivosTable _partoEventoIdTable(_$AppDatabase db) =>
      db.eventosReproductivos.createAlias(
        $_aliasNameGenerator(
          db.lactancias.partoEventoId,
          db.eventosReproductivos.id,
        ),
      );

  $$EventosReproductivosTableProcessedTableManager? get partoEventoId {
    final $_column = $_itemColumn<int>('parto_evento_id');
    if ($_column == null) return null;
    final manager = $$EventosReproductivosTableTableManager(
      $_db,
      $_db.eventosReproductivos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partoEventoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProduccionLecheTable, List<ProduccionLecheData>>
  _produccionLecheRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.produccionLeche,
    aliasName: $_aliasNameGenerator(
      db.lactancias.id,
      db.produccionLeche.lactanciaId,
    ),
  );

  $$ProduccionLecheTableProcessedTableManager get produccionLecheRefs {
    final manager = $$ProduccionLecheTableTableManager(
      $_db,
      $_db.produccionLeche,
    ).filter((f) => f.lactanciaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _produccionLecheRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LactanciasTableFilterComposer
    extends Composer<_$AppDatabase, $LactanciasTable> {
  $$LactanciasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombreReferencia => $composableBuilder(
    column: $table.nombreReferencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableFilterComposer get criaId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.criaId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventosReproductivosTableFilterComposer get partoEventoId {
    final $$EventosReproductivosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partoEventoId,
      referencedTable: $db.eventosReproductivos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosReproductivosTableFilterComposer(
            $db: $db,
            $table: $db.eventosReproductivos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> produccionLecheRefs(
    Expression<bool> Function($$ProduccionLecheTableFilterComposer f) f,
  ) {
    final $$ProduccionLecheTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produccionLeche,
      getReferencedColumn: (t) => t.lactanciaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduccionLecheTableFilterComposer(
            $db: $db,
            $table: $db.produccionLeche,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LactanciasTableOrderingComposer
    extends Composer<_$AppDatabase, $LactanciasTable> {
  $$LactanciasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaFin => $composableBuilder(
    column: $table.fechaFin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombreReferencia => $composableBuilder(
    column: $table.nombreReferencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableOrderingComposer get criaId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.criaId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventosReproductivosTableOrderingComposer get partoEventoId {
    final $$EventosReproductivosTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.partoEventoId,
          referencedTable: $db.eventosReproductivos,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosReproductivosTableOrderingComposer(
                $db: $db,
                $table: $db.eventosReproductivos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LactanciasTableAnnotationComposer
    extends Composer<_$AppDatabase, $LactanciasTable> {
  $$LactanciasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaInicio => $composableBuilder(
    column: $table.fechaInicio,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaFin =>
      $composableBuilder(column: $table.fechaFin, builder: (column) => column);

  GeneratedColumn<String> get nombreReferencia => $composableBuilder(
    column: $table.nombreReferencia,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => column,
  );

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GanadoTableAnnotationComposer get criaId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.criaId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EventosReproductivosTableAnnotationComposer get partoEventoId {
    final $$EventosReproductivosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.partoEventoId,
          referencedTable: $db.eventosReproductivos,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosReproductivosTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosReproductivos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> produccionLecheRefs<T extends Object>(
    Expression<T> Function($$ProduccionLecheTableAnnotationComposer a) f,
  ) {
    final $$ProduccionLecheTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.produccionLeche,
      getReferencedColumn: (t) => t.lactanciaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProduccionLecheTableAnnotationComposer(
            $db: $db,
            $table: $db.produccionLeche,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LactanciasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LactanciasTable,
          Lactancia,
          $$LactanciasTableFilterComposer,
          $$LactanciasTableOrderingComposer,
          $$LactanciasTableAnnotationComposer,
          $$LactanciasTableCreateCompanionBuilder,
          $$LactanciasTableUpdateCompanionBuilder,
          (Lactancia, $$LactanciasTableReferences),
          Lactancia,
          PrefetchHooks Function({
            bool ganadoId,
            bool criaId,
            bool partoEventoId,
            bool produccionLecheRefs,
          })
        > {
  $$LactanciasTableTableManager(_$AppDatabase db, $LactanciasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LactanciasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LactanciasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LactanciasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<DateTime> fechaInicio = const Value.absent(),
                Value<DateTime?> fechaFin = const Value.absent(),
                Value<int?> criaId = const Value.absent(),
                Value<int?> partoEventoId = const Value.absent(),
                Value<String> nombreReferencia = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => LactanciasCompanion(
                id: id,
                ganadoId: ganadoId,
                fechaInicio: fechaInicio,
                fechaFin: fechaFin,
                criaId: criaId,
                partoEventoId: partoEventoId,
                nombreReferencia: nombreReferencia,
                estado: estado,
                notas: notas,
                fechaCreacion: fechaCreacion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required DateTime fechaInicio,
                Value<DateTime?> fechaFin = const Value.absent(),
                Value<int?> criaId = const Value.absent(),
                Value<int?> partoEventoId = const Value.absent(),
                Value<String> nombreReferencia = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => LactanciasCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                fechaInicio: fechaInicio,
                fechaFin: fechaFin,
                criaId: criaId,
                partoEventoId: partoEventoId,
                nombreReferencia: nombreReferencia,
                estado: estado,
                notas: notas,
                fechaCreacion: fechaCreacion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LactanciasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                ganadoId = false,
                criaId = false,
                partoEventoId = false,
                produccionLecheRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (produccionLecheRefs) db.produccionLeche,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (ganadoId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.ganadoId,
                                    referencedTable: $$LactanciasTableReferences
                                        ._ganadoIdTable(db),
                                    referencedColumn:
                                        $$LactanciasTableReferences
                                            ._ganadoIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (criaId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.criaId,
                                    referencedTable: $$LactanciasTableReferences
                                        ._criaIdTable(db),
                                    referencedColumn:
                                        $$LactanciasTableReferences
                                            ._criaIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (partoEventoId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.partoEventoId,
                                    referencedTable: $$LactanciasTableReferences
                                        ._partoEventoIdTable(db),
                                    referencedColumn:
                                        $$LactanciasTableReferences
                                            ._partoEventoIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (produccionLecheRefs)
                        await $_getPrefetchedData<
                          Lactancia,
                          $LactanciasTable,
                          ProduccionLecheData
                        >(
                          currentTable: table,
                          referencedTable: $$LactanciasTableReferences
                              ._produccionLecheRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LactanciasTableReferences(
                                db,
                                table,
                                p0,
                              ).produccionLecheRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.lactanciaId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LactanciasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LactanciasTable,
      Lactancia,
      $$LactanciasTableFilterComposer,
      $$LactanciasTableOrderingComposer,
      $$LactanciasTableAnnotationComposer,
      $$LactanciasTableCreateCompanionBuilder,
      $$LactanciasTableUpdateCompanionBuilder,
      (Lactancia, $$LactanciasTableReferences),
      Lactancia,
      PrefetchHooks Function({
        bool ganadoId,
        bool criaId,
        bool partoEventoId,
        bool produccionLecheRefs,
      })
    >;
typedef $$ProduccionLecheTableCreateCompanionBuilder =
    ProduccionLecheCompanion Function({
      Value<int> id,
      required int ganadoId,
      Value<int?> lactanciaId,
      required DateTime fecha,
      required double litros,
    });
typedef $$ProduccionLecheTableUpdateCompanionBuilder =
    ProduccionLecheCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<int?> lactanciaId,
      Value<DateTime> fecha,
      Value<double> litros,
    });

final class $$ProduccionLecheTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ProduccionLecheTable,
          ProduccionLecheData
        > {
  $$ProduccionLecheTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.produccionLeche.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LactanciasTable _lactanciaIdTable(_$AppDatabase db) =>
      db.lactancias.createAlias(
        $_aliasNameGenerator(db.produccionLeche.lactanciaId, db.lactancias.id),
      );

  $$LactanciasTableProcessedTableManager? get lactanciaId {
    final $_column = $_itemColumn<int>('lactancia_id');
    if ($_column == null) return null;
    final manager = $$LactanciasTableTableManager(
      $_db,
      $_db.lactancias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lactanciaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProduccionLecheTableFilterComposer
    extends Composer<_$AppDatabase, $ProduccionLecheTable> {
  $$ProduccionLecheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get litros => $composableBuilder(
    column: $table.litros,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LactanciasTableFilterComposer get lactanciaId {
    final $$LactanciasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lactanciaId,
      referencedTable: $db.lactancias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LactanciasTableFilterComposer(
            $db: $db,
            $table: $db.lactancias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProduccionLecheTableOrderingComposer
    extends Composer<_$AppDatabase, $ProduccionLecheTable> {
  $$ProduccionLecheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get litros => $composableBuilder(
    column: $table.litros,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LactanciasTableOrderingComposer get lactanciaId {
    final $$LactanciasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lactanciaId,
      referencedTable: $db.lactancias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LactanciasTableOrderingComposer(
            $db: $db,
            $table: $db.lactancias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProduccionLecheTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProduccionLecheTable> {
  $$ProduccionLecheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<double> get litros =>
      $composableBuilder(column: $table.litros, builder: (column) => column);

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LactanciasTableAnnotationComposer get lactanciaId {
    final $$LactanciasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lactanciaId,
      referencedTable: $db.lactancias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LactanciasTableAnnotationComposer(
            $db: $db,
            $table: $db.lactancias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProduccionLecheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProduccionLecheTable,
          ProduccionLecheData,
          $$ProduccionLecheTableFilterComposer,
          $$ProduccionLecheTableOrderingComposer,
          $$ProduccionLecheTableAnnotationComposer,
          $$ProduccionLecheTableCreateCompanionBuilder,
          $$ProduccionLecheTableUpdateCompanionBuilder,
          (ProduccionLecheData, $$ProduccionLecheTableReferences),
          ProduccionLecheData,
          PrefetchHooks Function({bool ganadoId, bool lactanciaId})
        > {
  $$ProduccionLecheTableTableManager(
    _$AppDatabase db,
    $ProduccionLecheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProduccionLecheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProduccionLecheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProduccionLecheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<int?> lactanciaId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<double> litros = const Value.absent(),
              }) => ProduccionLecheCompanion(
                id: id,
                ganadoId: ganadoId,
                lactanciaId: lactanciaId,
                fecha: fecha,
                litros: litros,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                Value<int?> lactanciaId = const Value.absent(),
                required DateTime fecha,
                required double litros,
              }) => ProduccionLecheCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                lactanciaId: lactanciaId,
                fecha: fecha,
                litros: litros,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ProduccionLecheTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false, lactanciaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable:
                                    $$ProduccionLecheTableReferences
                                        ._ganadoIdTable(db),
                                referencedColumn:
                                    $$ProduccionLecheTableReferences
                                        ._ganadoIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (lactanciaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.lactanciaId,
                                referencedTable:
                                    $$ProduccionLecheTableReferences
                                        ._lactanciaIdTable(db),
                                referencedColumn:
                                    $$ProduccionLecheTableReferences
                                        ._lactanciaIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProduccionLecheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProduccionLecheTable,
      ProduccionLecheData,
      $$ProduccionLecheTableFilterComposer,
      $$ProduccionLecheTableOrderingComposer,
      $$ProduccionLecheTableAnnotationComposer,
      $$ProduccionLecheTableCreateCompanionBuilder,
      $$ProduccionLecheTableUpdateCompanionBuilder,
      (ProduccionLecheData, $$ProduccionLecheTableReferences),
      ProduccionLecheData,
      PrefetchHooks Function({bool ganadoId, bool lactanciaId})
    >;
typedef $$BitacoraTableCreateCompanionBuilder =
    BitacoraCompanion Function({
      Value<int> id,
      required String titulo,
      required String contenido,
      Value<DateTime> fechaCreacion,
      Value<DateTime> ultimaEdicion,
    });
typedef $$BitacoraTableUpdateCompanionBuilder =
    BitacoraCompanion Function({
      Value<int> id,
      Value<String> titulo,
      Value<String> contenido,
      Value<DateTime> fechaCreacion,
      Value<DateTime> ultimaEdicion,
    });

class $$BitacoraTableFilterComposer
    extends Composer<_$AppDatabase, $BitacoraTable> {
  $$BitacoraTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contenido => $composableBuilder(
    column: $table.contenido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaEdicion => $composableBuilder(
    column: $table.ultimaEdicion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BitacoraTableOrderingComposer
    extends Composer<_$AppDatabase, $BitacoraTable> {
  $$BitacoraTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contenido => $composableBuilder(
    column: $table.contenido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaEdicion => $composableBuilder(
    column: $table.ultimaEdicion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BitacoraTableAnnotationComposer
    extends Composer<_$AppDatabase, $BitacoraTable> {
  $$BitacoraTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get contenido =>
      $composableBuilder(column: $table.contenido, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimaEdicion => $composableBuilder(
    column: $table.ultimaEdicion,
    builder: (column) => column,
  );
}

class $$BitacoraTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BitacoraTable,
          BitacoraData,
          $$BitacoraTableFilterComposer,
          $$BitacoraTableOrderingComposer,
          $$BitacoraTableAnnotationComposer,
          $$BitacoraTableCreateCompanionBuilder,
          $$BitacoraTableUpdateCompanionBuilder,
          (
            BitacoraData,
            BaseReferences<_$AppDatabase, $BitacoraTable, BitacoraData>,
          ),
          BitacoraData,
          PrefetchHooks Function()
        > {
  $$BitacoraTableTableManager(_$AppDatabase db, $BitacoraTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BitacoraTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BitacoraTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BitacoraTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> contenido = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
                Value<DateTime> ultimaEdicion = const Value.absent(),
              }) => BitacoraCompanion(
                id: id,
                titulo: titulo,
                contenido: contenido,
                fechaCreacion: fechaCreacion,
                ultimaEdicion: ultimaEdicion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String titulo,
                required String contenido,
                Value<DateTime> fechaCreacion = const Value.absent(),
                Value<DateTime> ultimaEdicion = const Value.absent(),
              }) => BitacoraCompanion.insert(
                id: id,
                titulo: titulo,
                contenido: contenido,
                fechaCreacion: fechaCreacion,
                ultimaEdicion: ultimaEdicion,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BitacoraTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BitacoraTable,
      BitacoraData,
      $$BitacoraTableFilterComposer,
      $$BitacoraTableOrderingComposer,
      $$BitacoraTableAnnotationComposer,
      $$BitacoraTableCreateCompanionBuilder,
      $$BitacoraTableUpdateCompanionBuilder,
      (
        BitacoraData,
        BaseReferences<_$AppDatabase, $BitacoraTable, BitacoraData>,
      ),
      BitacoraData,
      PrefetchHooks Function()
    >;
typedef $$MovimientosFinancierosTableCreateCompanionBuilder =
    MovimientosFinancierosCompanion Function({
      Value<int> id,
      required String tipo,
      required double monto,
      required DateTime fecha,
      required String categoria,
      Value<int?> ganadoId,
      required String descripcion,
      Value<String?> proveedorComprador,
      Value<String?> notas,
      Value<DateTime> fechaRegistro,
    });
typedef $$MovimientosFinancierosTableUpdateCompanionBuilder =
    MovimientosFinancierosCompanion Function({
      Value<int> id,
      Value<String> tipo,
      Value<double> monto,
      Value<DateTime> fecha,
      Value<String> categoria,
      Value<int?> ganadoId,
      Value<String> descripcion,
      Value<String?> proveedorComprador,
      Value<String?> notas,
      Value<DateTime> fechaRegistro,
    });

final class $$MovimientosFinancierosTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MovimientosFinancierosTable,
          MovimientosFinanciero
        > {
  $$MovimientosFinancierosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.movimientosFinancieros.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager? get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id');
    if ($_column == null) return null;
    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MovimientosFinancierosTableFilterComposer
    extends Composer<_$AppDatabase, $MovimientosFinancierosTable> {
  $$MovimientosFinancierosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proveedorComprador => $composableBuilder(
    column: $table.proveedorComprador,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosFinancierosTableOrderingComposer
    extends Composer<_$AppDatabase, $MovimientosFinancierosTable> {
  $$MovimientosFinancierosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get monto => $composableBuilder(
    column: $table.monto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proveedorComprador => $composableBuilder(
    column: $table.proveedorComprador,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosFinancierosTableAnnotationComposer
    extends Composer<_$AppDatabase, $MovimientosFinancierosTable> {
  $$MovimientosFinancierosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<double> get monto =>
      $composableBuilder(column: $table.monto, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get proveedorComprador => $composableBuilder(
    column: $table.proveedorComprador,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MovimientosFinancierosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MovimientosFinancierosTable,
          MovimientosFinanciero,
          $$MovimientosFinancierosTableFilterComposer,
          $$MovimientosFinancierosTableOrderingComposer,
          $$MovimientosFinancierosTableAnnotationComposer,
          $$MovimientosFinancierosTableCreateCompanionBuilder,
          $$MovimientosFinancierosTableUpdateCompanionBuilder,
          (MovimientosFinanciero, $$MovimientosFinancierosTableReferences),
          MovimientosFinanciero,
          PrefetchHooks Function({bool ganadoId})
        > {
  $$MovimientosFinancierosTableTableManager(
    _$AppDatabase db,
    $MovimientosFinancierosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MovimientosFinancierosTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MovimientosFinancierosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MovimientosFinancierosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<double> monto = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<int?> ganadoId = const Value.absent(),
                Value<String> descripcion = const Value.absent(),
                Value<String?> proveedorComprador = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => MovimientosFinancierosCompanion(
                id: id,
                tipo: tipo,
                monto: monto,
                fecha: fecha,
                categoria: categoria,
                ganadoId: ganadoId,
                descripcion: descripcion,
                proveedorComprador: proveedorComprador,
                notas: notas,
                fechaRegistro: fechaRegistro,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tipo,
                required double monto,
                required DateTime fecha,
                required String categoria,
                Value<int?> ganadoId = const Value.absent(),
                required String descripcion,
                Value<String?> proveedorComprador = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaRegistro = const Value.absent(),
              }) => MovimientosFinancierosCompanion.insert(
                id: id,
                tipo: tipo,
                monto: monto,
                fecha: fecha,
                categoria: categoria,
                ganadoId: ganadoId,
                descripcion: descripcion,
                proveedorComprador: proveedorComprador,
                notas: notas,
                fechaRegistro: fechaRegistro,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MovimientosFinancierosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable:
                                    $$MovimientosFinancierosTableReferences
                                        ._ganadoIdTable(db),
                                referencedColumn:
                                    $$MovimientosFinancierosTableReferences
                                        ._ganadoIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MovimientosFinancierosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MovimientosFinancierosTable,
      MovimientosFinanciero,
      $$MovimientosFinancierosTableFilterComposer,
      $$MovimientosFinancierosTableOrderingComposer,
      $$MovimientosFinancierosTableAnnotationComposer,
      $$MovimientosFinancierosTableCreateCompanionBuilder,
      $$MovimientosFinancierosTableUpdateCompanionBuilder,
      (MovimientosFinanciero, $$MovimientosFinancierosTableReferences),
      MovimientosFinanciero,
      PrefetchHooks Function({bool ganadoId})
    >;
typedef $$PotrerosTableCreateCompanionBuilder =
    PotrerosCompanion Function({
      Value<int> id,
      required String nombre,
      Value<String> tipo,
      Value<double?> superficie,
      Value<int?> capacidad,
      Value<String?> notas,
      Value<double?> croquisX,
      Value<double?> croquisY,
      Value<double?> croquisW,
      Value<double?> croquisH,
      Value<String?> croquisColor,
      Value<DateTime> fechaCreacion,
    });
typedef $$PotrerosTableUpdateCompanionBuilder =
    PotrerosCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<String> tipo,
      Value<double?> superficie,
      Value<int?> capacidad,
      Value<String?> notas,
      Value<double?> croquisX,
      Value<double?> croquisY,
      Value<double?> croquisW,
      Value<double?> croquisH,
      Value<String?> croquisColor,
      Value<DateTime> fechaCreacion,
    });

final class $$PotrerosTableReferences
    extends BaseReferences<_$AppDatabase, $PotrerosTable, Potrero> {
  $$PotrerosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LotesTable, List<Lote>> _lotesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.lotes,
    aliasName: $_aliasNameGenerator(db.potreros.id, db.lotes.potreroId),
  );

  $$LotesTableProcessedTableManager get lotesRefs {
    final manager = $$LotesTableTableManager(
      $_db,
      $_db.lotes,
    ).filter((f) => f.potreroId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PotrerosTableFilterComposer
    extends Composer<_$AppDatabase, $PotrerosTable> {
  $$PotrerosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get superficie => $composableBuilder(
    column: $table.superficie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacidad => $composableBuilder(
    column: $table.capacidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get croquisX => $composableBuilder(
    column: $table.croquisX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get croquisY => $composableBuilder(
    column: $table.croquisY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get croquisW => $composableBuilder(
    column: $table.croquisW,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get croquisH => $composableBuilder(
    column: $table.croquisH,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get croquisColor => $composableBuilder(
    column: $table.croquisColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> lotesRefs(
    Expression<bool> Function($$LotesTableFilterComposer f) f,
  ) {
    final $$LotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lotes,
      getReferencedColumn: (t) => t.potreroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesTableFilterComposer(
            $db: $db,
            $table: $db.lotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PotrerosTableOrderingComposer
    extends Composer<_$AppDatabase, $PotrerosTable> {
  $$PotrerosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get superficie => $composableBuilder(
    column: $table.superficie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacidad => $composableBuilder(
    column: $table.capacidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get croquisX => $composableBuilder(
    column: $table.croquisX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get croquisY => $composableBuilder(
    column: $table.croquisY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get croquisW => $composableBuilder(
    column: $table.croquisW,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get croquisH => $composableBuilder(
    column: $table.croquisH,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get croquisColor => $composableBuilder(
    column: $table.croquisColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PotrerosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PotrerosTable> {
  $$PotrerosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<double> get superficie => $composableBuilder(
    column: $table.superficie,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capacidad =>
      $composableBuilder(column: $table.capacidad, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<double> get croquisX =>
      $composableBuilder(column: $table.croquisX, builder: (column) => column);

  GeneratedColumn<double> get croquisY =>
      $composableBuilder(column: $table.croquisY, builder: (column) => column);

  GeneratedColumn<double> get croquisW =>
      $composableBuilder(column: $table.croquisW, builder: (column) => column);

  GeneratedColumn<double> get croquisH =>
      $composableBuilder(column: $table.croquisH, builder: (column) => column);

  GeneratedColumn<String> get croquisColor => $composableBuilder(
    column: $table.croquisColor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => column,
  );

  Expression<T> lotesRefs<T extends Object>(
    Expression<T> Function($$LotesTableAnnotationComposer a) f,
  ) {
    final $$LotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lotes,
      getReferencedColumn: (t) => t.potreroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesTableAnnotationComposer(
            $db: $db,
            $table: $db.lotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PotrerosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PotrerosTable,
          Potrero,
          $$PotrerosTableFilterComposer,
          $$PotrerosTableOrderingComposer,
          $$PotrerosTableAnnotationComposer,
          $$PotrerosTableCreateCompanionBuilder,
          $$PotrerosTableUpdateCompanionBuilder,
          (Potrero, $$PotrerosTableReferences),
          Potrero,
          PrefetchHooks Function({bool lotesRefs})
        > {
  $$PotrerosTableTableManager(_$AppDatabase db, $PotrerosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PotrerosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PotrerosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PotrerosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<double?> superficie = const Value.absent(),
                Value<int?> capacidad = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<double?> croquisX = const Value.absent(),
                Value<double?> croquisY = const Value.absent(),
                Value<double?> croquisW = const Value.absent(),
                Value<double?> croquisH = const Value.absent(),
                Value<String?> croquisColor = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => PotrerosCompanion(
                id: id,
                nombre: nombre,
                tipo: tipo,
                superficie: superficie,
                capacidad: capacidad,
                notas: notas,
                croquisX: croquisX,
                croquisY: croquisY,
                croquisW: croquisW,
                croquisH: croquisH,
                croquisColor: croquisColor,
                fechaCreacion: fechaCreacion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<String> tipo = const Value.absent(),
                Value<double?> superficie = const Value.absent(),
                Value<int?> capacidad = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<double?> croquisX = const Value.absent(),
                Value<double?> croquisY = const Value.absent(),
                Value<double?> croquisW = const Value.absent(),
                Value<double?> croquisH = const Value.absent(),
                Value<String?> croquisColor = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => PotrerosCompanion.insert(
                id: id,
                nombre: nombre,
                tipo: tipo,
                superficie: superficie,
                capacidad: capacidad,
                notas: notas,
                croquisX: croquisX,
                croquisY: croquisY,
                croquisW: croquisW,
                croquisH: croquisH,
                croquisColor: croquisColor,
                fechaCreacion: fechaCreacion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PotrerosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lotesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (lotesRefs) db.lotes],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (lotesRefs)
                    await $_getPrefetchedData<Potrero, $PotrerosTable, Lote>(
                      currentTable: table,
                      referencedTable: $$PotrerosTableReferences
                          ._lotesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PotrerosTableReferences(db, table, p0).lotesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.potreroId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PotrerosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PotrerosTable,
      Potrero,
      $$PotrerosTableFilterComposer,
      $$PotrerosTableOrderingComposer,
      $$PotrerosTableAnnotationComposer,
      $$PotrerosTableCreateCompanionBuilder,
      $$PotrerosTableUpdateCompanionBuilder,
      (Potrero, $$PotrerosTableReferences),
      Potrero,
      PrefetchHooks Function({bool lotesRefs})
    >;
typedef $$LotesTableCreateCompanionBuilder =
    LotesCompanion Function({
      Value<int> id,
      required String nombre,
      Value<int?> potreroId,
      Value<String> proposito,
      Value<String> color,
      Value<String?> notas,
      Value<DateTime> fechaCreacion,
    });
typedef $$LotesTableUpdateCompanionBuilder =
    LotesCompanion Function({
      Value<int> id,
      Value<String> nombre,
      Value<int?> potreroId,
      Value<String> proposito,
      Value<String> color,
      Value<String?> notas,
      Value<DateTime> fechaCreacion,
    });

final class $$LotesTableReferences
    extends BaseReferences<_$AppDatabase, $LotesTable, Lote> {
  $$LotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PotrerosTable _potreroIdTable(_$AppDatabase db) => db.potreros
      .createAlias($_aliasNameGenerator(db.lotes.potreroId, db.potreros.id));

  $$PotrerosTableProcessedTableManager? get potreroId {
    final $_column = $_itemColumn<int>('potrero_id');
    if ($_column == null) return null;
    final manager = $$PotrerosTableTableManager(
      $_db,
      $_db.potreros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_potreroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$GanadoLotesTable, List<GanadoLote>>
  _ganadoLotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.ganadoLotes,
    aliasName: $_aliasNameGenerator(db.lotes.id, db.ganadoLotes.loteId),
  );

  $$GanadoLotesTableProcessedTableManager get ganadoLotesRefs {
    final manager = $$GanadoLotesTableTableManager(
      $_db,
      $_db.ganadoLotes,
    ).filter((f) => f.loteId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_ganadoLotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LotesTableFilterComposer extends Composer<_$AppDatabase, $LotesTable> {
  $$LotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get proposito => $composableBuilder(
    column: $table.proposito,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnFilters(column),
  );

  $$PotrerosTableFilterComposer get potreroId {
    final $$PotrerosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.potreroId,
      referencedTable: $db.potreros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PotrerosTableFilterComposer(
            $db: $db,
            $table: $db.potreros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> ganadoLotesRefs(
    Expression<bool> Function($$GanadoLotesTableFilterComposer f) f,
  ) {
    final $$GanadoLotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoLotes,
      getReferencedColumn: (t) => t.loteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoLotesTableFilterComposer(
            $db: $db,
            $table: $db.ganadoLotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LotesTableOrderingComposer
    extends Composer<_$AppDatabase, $LotesTable> {
  $$LotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get proposito => $composableBuilder(
    column: $table.proposito,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => ColumnOrderings(column),
  );

  $$PotrerosTableOrderingComposer get potreroId {
    final $$PotrerosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.potreroId,
      referencedTable: $db.potreros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PotrerosTableOrderingComposer(
            $db: $db,
            $table: $db.potreros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LotesTable> {
  $$LotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get proposito =>
      $composableBuilder(column: $table.proposito, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaCreacion => $composableBuilder(
    column: $table.fechaCreacion,
    builder: (column) => column,
  );

  $$PotrerosTableAnnotationComposer get potreroId {
    final $$PotrerosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.potreroId,
      referencedTable: $db.potreros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PotrerosTableAnnotationComposer(
            $db: $db,
            $table: $db.potreros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> ganadoLotesRefs<T extends Object>(
    Expression<T> Function($$GanadoLotesTableAnnotationComposer a) f,
  ) {
    final $$GanadoLotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ganadoLotes,
      getReferencedColumn: (t) => t.loteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoLotesTableAnnotationComposer(
            $db: $db,
            $table: $db.ganadoLotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LotesTable,
          Lote,
          $$LotesTableFilterComposer,
          $$LotesTableOrderingComposer,
          $$LotesTableAnnotationComposer,
          $$LotesTableCreateCompanionBuilder,
          $$LotesTableUpdateCompanionBuilder,
          (Lote, $$LotesTableReferences),
          Lote,
          PrefetchHooks Function({bool potreroId, bool ganadoLotesRefs})
        > {
  $$LotesTableTableManager(_$AppDatabase db, $LotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<int?> potreroId = const Value.absent(),
                Value<String> proposito = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => LotesCompanion(
                id: id,
                nombre: nombre,
                potreroId: potreroId,
                proposito: proposito,
                color: color,
                notas: notas,
                fechaCreacion: fechaCreacion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                Value<int?> potreroId = const Value.absent(),
                Value<String> proposito = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> fechaCreacion = const Value.absent(),
              }) => LotesCompanion.insert(
                id: id,
                nombre: nombre,
                potreroId: potreroId,
                proposito: proposito,
                color: color,
                notas: notas,
                fechaCreacion: fechaCreacion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$LotesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({potreroId = false, ganadoLotesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ganadoLotesRefs) db.ganadoLotes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (potreroId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.potreroId,
                                    referencedTable: $$LotesTableReferences
                                        ._potreroIdTable(db),
                                    referencedColumn: $$LotesTableReferences
                                        ._potreroIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ganadoLotesRefs)
                        await $_getPrefetchedData<
                          Lote,
                          $LotesTable,
                          GanadoLote
                        >(
                          currentTable: table,
                          referencedTable: $$LotesTableReferences
                              ._ganadoLotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LotesTableReferences(
                                db,
                                table,
                                p0,
                              ).ganadoLotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.loteId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LotesTable,
      Lote,
      $$LotesTableFilterComposer,
      $$LotesTableOrderingComposer,
      $$LotesTableAnnotationComposer,
      $$LotesTableCreateCompanionBuilder,
      $$LotesTableUpdateCompanionBuilder,
      (Lote, $$LotesTableReferences),
      Lote,
      PrefetchHooks Function({bool potreroId, bool ganadoLotesRefs})
    >;
typedef $$GanadoLotesTableCreateCompanionBuilder =
    GanadoLotesCompanion Function({
      Value<int> id,
      required int ganadoId,
      required int loteId,
      Value<DateTime> fechaAsignacion,
    });
typedef $$GanadoLotesTableUpdateCompanionBuilder =
    GanadoLotesCompanion Function({
      Value<int> id,
      Value<int> ganadoId,
      Value<int> loteId,
      Value<DateTime> fechaAsignacion,
    });

final class $$GanadoLotesTableReferences
    extends BaseReferences<_$AppDatabase, $GanadoLotesTable, GanadoLote> {
  $$GanadoLotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GanadoTable _ganadoIdTable(_$AppDatabase db) => db.ganado.createAlias(
    $_aliasNameGenerator(db.ganadoLotes.ganadoId, db.ganado.id),
  );

  $$GanadoTableProcessedTableManager get ganadoId {
    final $_column = $_itemColumn<int>('ganado_id')!;

    final manager = $$GanadoTableTableManager(
      $_db,
      $_db.ganado,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_ganadoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LotesTable _loteIdTable(_$AppDatabase db) => db.lotes.createAlias(
    $_aliasNameGenerator(db.ganadoLotes.loteId, db.lotes.id),
  );

  $$LotesTableProcessedTableManager get loteId {
    final $_column = $_itemColumn<int>('lote_id')!;

    final manager = $$LotesTableTableManager(
      $_db,
      $_db.lotes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_loteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GanadoLotesTableFilterComposer
    extends Composer<_$AppDatabase, $GanadoLotesTable> {
  $$GanadoLotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaAsignacion => $composableBuilder(
    column: $table.fechaAsignacion,
    builder: (column) => ColumnFilters(column),
  );

  $$GanadoTableFilterComposer get ganadoId {
    final $$GanadoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableFilterComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesTableFilterComposer get loteId {
    final $$LotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesTableFilterComposer(
            $db: $db,
            $table: $db.lotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoLotesTableOrderingComposer
    extends Composer<_$AppDatabase, $GanadoLotesTable> {
  $$GanadoLotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaAsignacion => $composableBuilder(
    column: $table.fechaAsignacion,
    builder: (column) => ColumnOrderings(column),
  );

  $$GanadoTableOrderingComposer get ganadoId {
    final $$GanadoTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableOrderingComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesTableOrderingComposer get loteId {
    final $$LotesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesTableOrderingComposer(
            $db: $db,
            $table: $db.lotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoLotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $GanadoLotesTable> {
  $$GanadoLotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaAsignacion => $composableBuilder(
    column: $table.fechaAsignacion,
    builder: (column) => column,
  );

  $$GanadoTableAnnotationComposer get ganadoId {
    final $$GanadoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.ganadoId,
      referencedTable: $db.ganado,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GanadoTableAnnotationComposer(
            $db: $db,
            $table: $db.ganado,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LotesTableAnnotationComposer get loteId {
    final $$LotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.loteId,
      referencedTable: $db.lotes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LotesTableAnnotationComposer(
            $db: $db,
            $table: $db.lotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GanadoLotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GanadoLotesTable,
          GanadoLote,
          $$GanadoLotesTableFilterComposer,
          $$GanadoLotesTableOrderingComposer,
          $$GanadoLotesTableAnnotationComposer,
          $$GanadoLotesTableCreateCompanionBuilder,
          $$GanadoLotesTableUpdateCompanionBuilder,
          (GanadoLote, $$GanadoLotesTableReferences),
          GanadoLote,
          PrefetchHooks Function({bool ganadoId, bool loteId})
        > {
  $$GanadoLotesTableTableManager(_$AppDatabase db, $GanadoLotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GanadoLotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GanadoLotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GanadoLotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ganadoId = const Value.absent(),
                Value<int> loteId = const Value.absent(),
                Value<DateTime> fechaAsignacion = const Value.absent(),
              }) => GanadoLotesCompanion(
                id: id,
                ganadoId: ganadoId,
                loteId: loteId,
                fechaAsignacion: fechaAsignacion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ganadoId,
                required int loteId,
                Value<DateTime> fechaAsignacion = const Value.absent(),
              }) => GanadoLotesCompanion.insert(
                id: id,
                ganadoId: ganadoId,
                loteId: loteId,
                fechaAsignacion: fechaAsignacion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GanadoLotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ganadoId = false, loteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (ganadoId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.ganadoId,
                                referencedTable: $$GanadoLotesTableReferences
                                    ._ganadoIdTable(db),
                                referencedColumn: $$GanadoLotesTableReferences
                                    ._ganadoIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (loteId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.loteId,
                                referencedTable: $$GanadoLotesTableReferences
                                    ._loteIdTable(db),
                                referencedColumn: $$GanadoLotesTableReferences
                                    ._loteIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GanadoLotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GanadoLotesTable,
      GanadoLote,
      $$GanadoLotesTableFilterComposer,
      $$GanadoLotesTableOrderingComposer,
      $$GanadoLotesTableAnnotationComposer,
      $$GanadoLotesTableCreateCompanionBuilder,
      $$GanadoLotesTableUpdateCompanionBuilder,
      (GanadoLote, $$GanadoLotesTableReferences),
      GanadoLote,
      PrefetchHooks Function({bool ganadoId, bool loteId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$GanadoTableTableManager get ganado =>
      $$GanadoTableTableManager(_db, _db.ganado);
  $$GanadoFotosTableTableManager get ganadoFotos =>
      $$GanadoFotosTableTableManager(_db, _db.ganadoFotos);
  $$EventosSalidaTableTableManager get eventosSalida =>
      $$EventosSalidaTableTableManager(_db, _db.eventosSalida);
  $$PesajesTableTableManager get pesajes =>
      $$PesajesTableTableManager(_db, _db.pesajes);
  $$MedicamentosTableTableManager get medicamentos =>
      $$MedicamentosTableTableManager(_db, _db.medicamentos);
  $$EventosSanitariosTableTableManager get eventosSanitarios =>
      $$EventosSanitariosTableTableManager(_db, _db.eventosSanitarios);
  $$EventosReproductivosTableTableManager get eventosReproductivos =>
      $$EventosReproductivosTableTableManager(_db, _db.eventosReproductivos);
  $$LactanciasTableTableManager get lactancias =>
      $$LactanciasTableTableManager(_db, _db.lactancias);
  $$ProduccionLecheTableTableManager get produccionLeche =>
      $$ProduccionLecheTableTableManager(_db, _db.produccionLeche);
  $$BitacoraTableTableManager get bitacora =>
      $$BitacoraTableTableManager(_db, _db.bitacora);
  $$MovimientosFinancierosTableTableManager get movimientosFinancieros =>
      $$MovimientosFinancierosTableTableManager(
        _db,
        _db.movimientosFinancieros,
      );
  $$PotrerosTableTableManager get potreros =>
      $$PotrerosTableTableManager(_db, _db.potreros);
  $$LotesTableTableManager get lotes =>
      $$LotesTableTableManager(_db, _db.lotes);
  $$GanadoLotesTableTableManager get ganadoLotes =>
      $$GanadoLotesTableTableManager(_db, _db.ganadoLotes);
}
