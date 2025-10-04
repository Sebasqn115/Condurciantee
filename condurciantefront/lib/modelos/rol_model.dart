// Un enum es un tipo especial que representa un conjunto fijo de constantes.
// Es mucho más seguro que usar Strings ("Comerciante", "Conductor") porque
// previene errores de escritura.
enum RolUsuario {
  comerciante,
  conductor,
  indefinido // El estado inicial antes de que el usuario elija.
}