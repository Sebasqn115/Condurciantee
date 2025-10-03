from django.db import models

# Create your models here.
class Oferta(models.Model):
    id_oferta = models.AutoField(primary_key=True)
    dias = models.DateTimeField()
    cantidadViajes = models.IntegerField('Cantidad de viajes')
    horaInicio = models.DateTimeField()
    horaFin = models.DateTimeField()
    precio = models.DecimalField('Precio', max_digits=7, decimal_places=2)
    disponibles = models.CharField('Ofertas Disponibles', max_length=200)
    