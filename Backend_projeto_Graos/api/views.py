from pathlib import Path

from django.conf import settings
from rest_framework.views import APIView
from django.contrib.auth.models import User
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework import status, generics, permissions

from .analise_graos_service import analisar_imagem
from .serializers import RegisterSerializer

class HelloProtectedView(APIView):
    """
    View simples para testar se o JWT está funcionando.
    GET /api/hello/ com Authorization: Bearer <token>
    """
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user
        return Response({
            "message": "Rota protegida OK",
            "user": user.username,
        })

class RegisterView(generics.CreateAPIView):
    queryset = User.objects.all()
    serializer_class = RegisterSerializer
    permission_classes = [permissions.AllowAny]


class AnalyzeGrainsView(APIView):
    """
    Endpoint que recebe uma imagem e roda a análise de grãos.
    Espera multipart/form-data com campo 'image'.
    """
    permission_classes = [IsAuthenticated]

    def post(self, request):
        arquivo = request.FILES.get("image")

        if not arquivo:
            return Response(
                {"success": False, "message": "Nenhuma imagem enviada. Use o campo 'image'."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        # Salvar a imagem original em MEDIA_ROOT/uploads
        uploads_dir = Path(settings.MEDIA_ROOT) / "uploads"
        uploads_dir.mkdir(parents=True, exist_ok=True)

        caminho_arquivo = uploads_dir / arquivo.name
        with open(caminho_arquivo, "wb+") as dest:
            for chunk in arquivo.chunks():
                dest.write(chunk)

        try:
            resultado = analisar_imagem(caminho_arquivo)
        except Exception as e:
            print("[ERRO ANALISE]", e)
            return Response(
                {"success": False, "message": "Erro ao processar imagem."},
                status=status.HTTP_500_INTERNAL_SERVER_ERROR,
            )

        if not resultado.get("success", False):
            # Quando o service retornar success=False (ex: nenhum grão detectado)
            return Response(resultado, status=status.HTTP_400_BAD_REQUEST)

        return Response(resultado, status=status.HTTP_200_OK)
