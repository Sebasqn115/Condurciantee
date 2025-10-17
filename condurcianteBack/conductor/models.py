from django.db import models
from rol.models import RolModel
from vehiculo.models import VehiculoModel


################################################
##  ConductorModel
## Campos de la BD
################################################

class ConductorModel(models.Model):
    id_conductor = models.AutoField(primary_key=True)
    nombre = models.CharField('Nombre', max_length=100)
    dias_disponibles = models.JSONField('Días disponibles', default=list, blank=True)
    ap_paterno = models.CharField('Apellido paterno', max_length=100)
    ap_materno = models.CharField('Apellido materno', max_length=100)
    contrasenia = models.CharField('Contraseña', max_length=128)
    id_rol = models.ForeignKey(RolModel, verbose_name='Tipo de rol', on_delete=models.CASCADE)
    id_vehiculo = models.ForeignKey(VehiculoModel, verbose_name='Vehiculo', on_delete=models.CASCADE)
#    usuario = models.OneToOneField(User, verbose_name="usuario", on_delete=models.CASCADE, null=True, blank=True) #permite que solo exista 1 comerciante ligado a un usuario
