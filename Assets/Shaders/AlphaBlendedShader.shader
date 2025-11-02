Shader "Basics/AlphaBlendedShader"
{
	Properties
	{
		// ShaderFriendlyName(HumanFriendlyName, Property)
		_BaseColor("Base Color", Color) = (1, 1, 1, 1)
		_BaseTexture("Base Texture", 2D) = "white" {}
		[Enum(UnityEngine.Rendering.BlendMode)] _SrcBlend("Source Blend Mode", Integer) = 5 // 5 represents the SrcAlpha Enum
		[Enum(UnityEngine.Rendering.BlendMode)] _DstBlend("Destination Blend Mode", Integer) = 10 // 10 represents the OneMinusSrcAlpha Enum
	}

	SubShader
	{
		Tags
		{
			"RenderPipeline" = "UniversalPipeline"
			"RenderType" = "Transparent"
			"Queue" = "Transparent"
		}

		Pass 
		{
			Blend [_SrcBlend] [_DstBlend]

			//HLSL Code is written in this block
			HLSLPROGRAM
			#pragma vertex vert
			#pragma fragment frag

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

			CBUFFER_START(UnityPerMaterial)
				float4 _BaseColor;
				float4 _BaseTexture_ST; // Scaling and Translation
			CBUFFER_END

			TEXTURE2D(_BaseTexture);
			SAMPLER(sampler_BaseTexture);

			struct appData 
			{
				float4 positionOS : POSITION;	//object space
				float2 textureUV: TEXCOORD0;
			};

			struct v2f	//vertex to fragment
			{
				float4 positionCS : SV_POSITION;	//clip space
				float2 textureUV : TEXCOORD0;
			};

			v2f vert(appData v)
			{
				v2f output = (v2f)0;	// make sure that struct has default values
				output.positionCS = TransformObjectToHClip(v.positionOS);
				output.textureUV = TRANSFORM_TEX(v.textureUV, _BaseTexture);	//to consider the scaling and translation
				return output;
			}

			float4 frag(v2f input) : SV_TARGET
			{
				float4 textureColor = SAMPLE_TEXTURE2D(_BaseTexture, sampler_BaseTexture, input.textureUV);
				return textureColor * _BaseColor;
			}

			ENDHLSL
		}
	}
}