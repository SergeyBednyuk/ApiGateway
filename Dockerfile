FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS base
USER $APP_UID
WORKDIR /app
EXPOSE 8080
EXPOSE 8081

FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
ARG BUILD_CONFIGURATION=Release
WORKDIR /src

# FIX: Add the folder name to the paths
COPY ["MindCalm.ApiGateway/MindCalm.ApiGateway.csproj", "MindCalm.ApiGateway/"]
RUN dotnet restore "MindCalm.ApiGateway/MindCalm.ApiGateway.csproj"

COPY . .

WORKDIR "/src/MindCalm.ApiGateway"
RUN dotnet build "./MindCalm.ApiGateway.csproj" -c $BUILD_CONFIGURATION -o /app/build

FROM build AS publish
ARG BUILD_CONFIGURATION=Release
RUN dotnet publish "./MindCalm.ApiGateway.csproj" -c $BUILD_CONFIGURATION -o /app/publish /p:UseAppHost=false

FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "MindCalm.ApiGateway.dll"]