from django.db import models

# Create your models here.
class ConductorM(models.Model):
    nombre = models.CharField(max_length=100)
    licencia = models.CharField(max_length=50)
    activo = models.BooleanField(default=True)

    