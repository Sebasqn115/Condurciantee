from django.db import models

# Create your models here.
class RolModel(models.Model):
    id_rol = models.AutoField(primary_key=True)
    tipoRol = models.CharField('Tipo de rol', max_length=50)