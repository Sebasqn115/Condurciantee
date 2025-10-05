from django.db import models

# Create your models here.
class VehiculoModel(models.Model):
    id_vehiculo = models.AutoField(primary_key=True)
    placas = models.CharField('Placa', max_length=7)
    tipoVehiculo = models.CharField('Tipo de vehiculo', max_length=100)