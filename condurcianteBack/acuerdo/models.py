from django.db import models

# Create your models here.
class Acuerdo(models.Model):
    id_acuerdo = models.AutoField(primary_key=True)
    estadoAcuerdo = models.CharField('Estado del acuerdo', max_length=50)
    viajesRealizados = models.IntegerField('Viajes realizados')
