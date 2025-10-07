from rest_framework import serializers
from .models import ViajeModel

# Create your views here.
class ViajeSerializer(serializers.ModelSerializer):
    class Meta:
        model = ViajeModel
        fields = '__all__'
